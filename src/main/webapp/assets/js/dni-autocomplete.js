(function () {
    "use strict";
    var temporizadores = new WeakMap();
    var solicitudes = new WeakMap();
    var valoresAutocompletados = new WeakMap();

    function vincular() {
        document.querySelectorAll("[data-autocompletar-dni]").forEach(function (dni) {
            if (dni.dataset.dniVinculado === "true") return;
            dni.dataset.dniVinculado = "true";
            dni.addEventListener("input", function () {
                var form = dni.closest("form");
                var nombre = form && form.querySelector(dni.dataset.nombreObjetivo || "[name='nombre']");
                var apellido = form && form.querySelector(dni.dataset.apellidoObjetivo || "[name='apellido']");
                var estado = form && form.querySelector(dni.dataset.estadoObjetivo || "[data-estado-dni]");
                var vista = form && form.querySelector(dni.dataset.vistaObjetivo || "[data-vista-dni]");
                var previo = valoresAutocompletados.get(dni);
                if (previo) {
                    if (nombre && nombre.value === previo.nombre) nombre.value = "";
                    if (apellido && apellido.value === previo.apellido) apellido.value = "";
                    valoresAutocompletados.delete(dni);
                }
                clearTimeout(temporizadores.get(dni));
                var id = {};
                solicitudes.set(dni, id);
                dni.value = dni.value.replace(/\D/g, "").slice(0, 8);
                var numero = dni.value;
                if (numero.length !== 8) {
                    if (vista) vista.textContent = "";
                    if (estado) { estado.textContent = numero ? "Completa los 8 dígitos para consultar." : "Al completar los 8 dígitos, consultaremos Decolecta para obtener los nombres."; estado.className = "form-text"; }
                    return;
                }
                var consultar = function () {
                    if (vista) vista.textContent = "";
                    if (estado) { estado.textContent = "Consultando DNI…"; estado.className = "form-text"; }
                    var csrf = form && form.querySelector("[name='_csrf']");
                    var cuerpo = new URLSearchParams({ dni: numero });
                    if (csrf) cuerpo.set("_csrf", csrf.value);
                    fetch((dni.dataset.url || ((window.contextPath || "") + "/consulta-dni")), {
                        method: "POST", credentials: "same-origin",
                        headers: { "Accept": "application/json", "Content-Type": "application/x-www-form-urlencoded;charset=UTF-8", "X-Requested-With": "fetch" },
                        body: cuerpo.toString()
                    }).then(function (respuesta) {
                        return respuesta.json().then(function (datos) { return { ok: respuesta.ok, datos: datos }; });
                    }).then(function (resultado) {
                        if (solicitudes.get(dni) !== id || dni.value !== numero) return;
                        if (!resultado.ok || !resultado.datos.encontrado) throw new Error(resultado.datos.mensaje || "No se encontraron datos para ese DNI.");
                        var autocompletados = { nombre: resultado.datos.nombre, apellido: resultado.datos.apellido };
                        if (nombre && (!nombre.value || nombre.value === (previo && previo.nombre))) nombre.value = autocompletados.nombre;
                        if (apellido && (!apellido.value || apellido.value === (previo && previo.apellido))) apellido.value = autocompletados.apellido;
                        valoresAutocompletados.set(dni, autocompletados);
                        if (vista) vista.textContent = "DNI identificado: " + autocompletados.nombre + " " + autocompletados.apellido;
                        if (estado) { estado.textContent = "Datos completados; revísalos antes de guardar."; estado.className = "form-text text-success"; }
                    }).catch(function (error) {
                        if (solicitudes.get(dni) !== id || dni.value !== numero) return;
                        if (vista) vista.textContent = "";
                        if (estado) { estado.textContent = (error.message || "No se pudo consultar el DNI.") + " Puedes completar los datos manualmente."; estado.className = "form-text text-danger"; }
                    });
                };
                temporizadores.set(dni, setTimeout(consultar, 350));
            });
        });
    }
    if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", vincular);
    else vincular();
    document.addEventListener("spa:page-loaded", vincular);
    new MutationObserver(vincular).observe(document.documentElement, { childList: true, subtree: true });
})();
