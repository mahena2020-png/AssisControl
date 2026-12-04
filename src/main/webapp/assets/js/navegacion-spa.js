/**
 * Navegación estilo SPA sin salir de Java/JSP: intercepta los clics en enlaces internos,
 * trae la página por fetch() y reemplaza solo ".page-content" (sidebar/topbar quedan quietos,
 * sin el parpadeo de una recarga completa). El servidor sigue devolviendo HTML normal como
 * siempre; esto es puramente progresivo, si algo falla se cae a una navegación real.
 */
(function () {
    "use strict";

    function obtenerContenedor() {
        return document.querySelector(".page-content");
    }

    /** true si el enlace debe interceptarse; false si debe comportarse como un <a> normal. */
    function esNavegable(enlace) {
        if (!enlace || !enlace.getAttribute("href")) {
            return false;
        }
        // data-bs-toggle marca triggers de Bootstrap (collapse del submenu, dropdown, modal,
        // offcanvas): esos no son navegación real, son comportamiento en la misma página.
        if (enlace.hasAttribute("data-bs-toggle") || enlace.hasAttribute("data-no-ajax")
                || enlace.target || enlace.hasAttribute("download")) {
            return false;
        }
        var url;
        try {
            url = new URL(enlace.href, location.href);
        } catch (e) {
            return false;
        }
        if (url.origin !== location.origin || (url.protocol !== "http:" && url.protocol !== "https:")) {
            return false;
        }
        // Mismo documento, solo cambia el "#hash" (ej. anclas): dejar el comportamiento nativo.
        if (url.pathname === location.pathname && url.search === location.search && url.hash) {
            return false;
        }
        return true;
    }

    // En localhost una pagina puede tardar menos que la propia animacion de la barra (.4s),
    // dejandola "cortada" a medio crecer en vez de completar el recorrido. Por eso se muestra
    // recien a los 150ms de haber arrancado el fetch, y solo si para entonces sigue en curso:
    // asi una carga rapida ni la llega a mostrar, y una mas lenta la ve crecer completa.
    var temporizadorBarraCarga = null;
    var barraCargaVisible = false;

    function mostrarBarraCarga() {
        temporizadorBarraCarga = setTimeout(function () {
            barraCargaVisible = true;
            document.body.classList.add("cargando-pagina");
        }, 150);
    }

    function ocultarBarraCarga() {
        clearTimeout(temporizadorBarraCarga);
        if (barraCargaVisible) {
            barraCargaVisible = false;
            document.body.classList.remove("cargando-pagina");
        }
    }

    /**
     * Los <script> insertados via innerHTML no se ejecutan (lo bloquea el navegador), asi que
     * cada uno se reemplaza por un <script> nuevo creado a mano: eso si dispara su ejecucion.
     */
    function ejecutarScripts(contenedor) {
        contenedor.querySelectorAll("script").forEach(function (viejo) {
            var nuevo = document.createElement("script");
            Array.prototype.forEach.call(viejo.attributes, function (atributo) {
                nuevo.setAttribute(atributo.name, atributo.value);
            });
            nuevo.textContent = viejo.textContent;
            viejo.replaceWith(nuevo);
        });
    }

    /**
     * Resalta en el sidebar (que no se reemplaza, vive fuera de .page-content) la opcion que
     * corresponde a la URL actual, comparando el "pathname" de cada enlace del menu contra el
     * de la pagina recien cargada. Generico a proposito: un modulo nuevo que agregues al sidebar
     * queda resaltado solo, sin tener que tocar este archivo.
     */
    function actualizarSidebarActivo(pathname) {
        document.querySelectorAll(".sidebar .nav-link[href]").forEach(function (enlace) {
            if (enlace.classList.contains("submenu-toggle")) {
                return;
            }
            var esActivo = new URL(enlace.href, location.href).pathname === pathname;
            enlace.classList.toggle("active", esActivo);
        });

        // El submenu ("Gestión") se marca activo/abierto si uno de sus hijos quedo activo.
        document.querySelectorAll(".submenu-toggle").forEach(function (toggle) {
            var contenedorHijos = document.getElementById(toggle.getAttribute("aria-controls"));
            var abrir = !!(contenedorHijos && contenedorHijos.querySelector(".nav-link.active"));
            toggle.classList.toggle("active", abrir);
            toggle.setAttribute("aria-expanded", abrir ? "true" : "false");
            if (contenedorHijos) {
                contenedorHijos.classList.toggle("show", abrir);
            }
        });
    }

    /** Mueve el foco al titulo de la nueva pagina, para que lectores de pantalla anuncien el cambio. */
    function enfocarTitulo(contenedor) {
        var titulo = contenedor.querySelector("h1, h2, h3, .page-title");
        if (titulo) {
            if (!titulo.hasAttribute("tabindex")) {
                titulo.setAttribute("tabindex", "-1");
            }
            titulo.focus({ preventScroll: true });
        }
    }

    function cargarPagina(url, agregarHistorial) {
        var contenedorActual = obtenerContenedor();
        if (!contenedorActual) {
            // Estamos en una pagina sin layout de app (login, error): navegacion real y listo.
            window.location.href = url;
            return;
        }

        mostrarBarraCarga();
        fetch(url, { headers: { "X-Requested-With": "fetch" } })
            .then(function (respuesta) {
                return respuesta.text().then(function (html) {
                    return { html: html, url: respuesta.url };
                });
            })
            .then(function (resultado) {
                var documentoNuevo = new DOMParser().parseFromString(resultado.html, "text/html");
                var contenidoNuevo = documentoNuevo.querySelector(".page-content");
                if (!contenidoNuevo) {
                    // La respuesta no tiene el layout de la app (ej. la sesion vencio y el
                    // servidor redirigio a /login): mejor una navegacion real que injertar un
                    // formulario de login a la fuerza dentro del layout actual.
                    window.location.href = resultado.url;
                    return;
                }

                document.title = documentoNuevo.title;
                contenedorActual.innerHTML = contenidoNuevo.innerHTML;
                actualizarSidebarActivo(new URL(resultado.url).pathname);
                ejecutarScripts(contenedorActual);

                if (agregarHistorial) {
                    history.pushState({ navegacionAjax: true }, documentoNuevo.title, resultado.url);
                }
                window.scrollTo(0, 0);
                enfocarTitulo(contenedorActual);
            })
            .catch(function () {
                window.location.href = url;
            })
            .finally(ocultarBarraCarga);
    }

    document.addEventListener("click", function (evento) {
        if (evento.defaultPrevented || evento.button !== 0
                || evento.metaKey || evento.ctrlKey || evento.shiftKey || evento.altKey) {
            return;
        }
        var enlace = evento.target.closest("a");
        if (!esNavegable(enlace)) {
            return;
        }
        evento.preventDefault();
        if (new URL(enlace.href, location.href).href === location.href) {
            return;
        }
        cargarPagina(enlace.href, true);
    });

    window.addEventListener("popstate", function () {
        cargarPagina(location.href, false);
    });
})();
