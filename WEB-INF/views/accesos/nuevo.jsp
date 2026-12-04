<%@ include file="/WEB-INF/views/layout/head.jspf" %>
<c:set var="activo" value="asistencias" />
<%@ include file="/WEB-INF/views/layout/menu.jspf" %>

<div class="page-header">
    <div>
        <h3 class="page-title">Verificar matrícula e ingreso</h3>
        <p class="page-subtitle">Solo registra la asistencia cuando la matrícula esté vigente y el carné coincida con el estudiante presente.</p>
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb">
                <li class="breadcrumb-item"><a href="${ctx}/dashboard">Inicio</a></li>
                <li class="breadcrumb-item"><a href="${ctx}/accesos-detalle">Asistencias</a></li>
                <li class="breadcrumb-item active" aria-current="page">Verificar estudiante</li>
            </ol>
        </nav>
    </div>
</div>

<div class="row justify-content-center">
    <div class="col-12 col-lg-7">
        <div class="card border-0 shadow-sm rounded-4">
            <div class="card-body p-4">
                <form method="post" action="${ctx}/accesos-detalle" autocomplete="off" data-cargando novalidate>
                    <input type="hidden" name="_csrf" value="${sessionScope.csrf}">
                    <input type="hidden" name="accion" value="registrar">

                    <div class="alert alert-info" role="note">
                        <strong><i class="fa-solid fa-shield-halved me-1"></i>Regla de ingreso</strong>
                        <div id="reglaTipoPersona" class="small mt-1">Para estudiantes, la ficha debe indicar “Matriculado vigente”. Para docentes, el DNI debe corresponder a una cuenta docente activa.</div>
                    </div>

                    <div class="mb-3">
                        <label class="form-label" for="tipoPersona">Tipo de persona</label>
                        <select class="form-select" id="tipoPersona" name="tipoPersona" required>
                            <option value="ESTUDIANTE">Estudiante</option>
                            <option value="DOCENTE">Docente</option>
                        </select>
                    </div>

                    <section id="zonaCarnetDigital" class="mb-4 p-3 p-md-4 rounded-3 border bg-light">
                        <label class="form-label fw-bold" for="codigoCarnet"><i class="fa-solid fa-barcode me-2 text-primary"></i>Escanear carné digital del estudiante</label>
                        <div class="input-group input-group-lg"><input type="text" class="form-control" id="codigoCarnet" name="codigoCarnet" autocomplete="off" spellcheck="false" placeholder="Enfoca el lector aquí y escanea el código" autofocus><button class="btn btn-primary" type="button" id="botonValidarCarnet"><i class="fa-solid fa-check me-1"></i>Validar</button><button class="btn btn-outline-primary" type="button" id="botonCamaraCarnet"><i class="fa-solid fa-camera me-1"></i>Cámara</button></div>
                        <div id="selectorCamaraWrap" class="mt-2" hidden>
                            <label class="form-label small mb-1" for="selectorCamaraCarnet">Seleccionar cámara</label>
                            <select id="selectorCamaraCarnet" class="form-select form-select-sm" aria-label="Seleccionar cámara"></select>
                        </div>
                        <div id="estadoCodigoCarnet" class="form-text mt-2" aria-live="polite">El lector USB funciona como teclado. También puedes usar la cámara del dispositivo o buscar manualmente por DNI.</div>
                        <video id="videoCarnet" class="w-100 mt-3 rounded-3" playsinline muted hidden style="max-height:340px;object-fit:contain;background:#101c28"></video>
                    </section>

                    <div class="mb-3">
                        <label class="form-label d-block">Movimiento</label>
                        <div class="btn-group w-100" role="group">
                            <input type="radio" class="btn-check" name="tipoAcceso" id="tipoIngreso" value="INGRESO" checked>
                            <label class="btn btn-outline-success" for="tipoIngreso">
                                <i class="fa-solid fa-right-to-bracket me-1"></i>Ingreso
                            </label>
                            <input type="radio" class="btn-check" name="tipoAcceso" id="tipoSalida" value="SALIDA">
                            <label class="btn btn-outline-warning" for="tipoSalida">
                                <i class="fa-solid fa-right-from-bracket me-1"></i>Salida
                            </label>
                        </div>
                    </div>

                    <div class="mb-3">
                        <label id="etiquetaDni" class="form-label" for="dniEstudiante">DNI para comprobar matrícula</label>
                        <input type="text" class="form-control form-control-lg" id="dniEstudiante" name="dniEstudiante"
                               inputmode="numeric" autocomplete="off" maxlength="8" pattern="[0-9]{8}"
                               placeholder="Escanea el carné o escribe el DNI (8 dígitos)"
                               aria-describedby="estadoBusquedaDni" required>
                        <div id="estadoBusquedaDni" class="alert alert-info py-2 mb-2" role="status" aria-live="polite">Ingresa los 8 dígitos para comprobar matrícula vigente.</div>
                        <div id="fichaEstudianteDni" class="dni-match-card" aria-live="polite" hidden>
                            <span class="dni-match-icon"><i class="fa-solid fa-user-check"></i></span>
                            <div><strong id="fichaDecision">PADRÓN ACTIVO</strong><span id="fichaNombre"></span><span id="fichaCodigo"></span><small id="fichaPrograma"></small></div>
                        </div>
                    </div>

                    <div class="form-check mb-4 p-3 border rounded-3 bg-light">
                        <input class="form-check-input ms-0 me-2" type="checkbox" id="identidadConfirmada" name="identidadConfirmada" value="on" disabled required>
                        <label class="form-check-label fw-semibold" for="identidadConfirmada">Confirmo que la foto del carné institucional corresponde a la persona presente.</label>
                        <div class="form-text ms-4">No confirmes el ingreso basándote únicamente en un DNI dictado por la persona.</div>
                    </div>

                    <div class="mb-4">
                        <label class="form-label" for="observacion">Observación (opcional)</label>
                        <input type="text" class="form-control" id="observacion" name="observacion" maxlength="255"
                               placeholder="Ej: llegó tarde, salida por permiso...">
                    </div>

                    <div class="d-flex justify-content-end gap-2">
                        <a href="${ctx}/accesos-detalle" class="btn btn-outline-secondary">Cancelar</a>
                        <button id="registrarAcceso" type="submit" class="btn btn-primary" disabled>
                            <i class="fa-solid fa-shield-halved me-1"></i><span>Verifica el padrón y el carné</span>
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</div>

<script src="${ctx}/assets/libs/zxing-library.min.js"></script>
<script>
    (function () {
        var dni = document.getElementById("dniEstudiante");
        var estado = document.getElementById("estadoBusquedaDni");
        var ficha = document.getElementById("fichaEstudianteDni");
        var identidad = document.getElementById("identidadConfirmada");
        var registrar = document.getElementById("registrarAcceso");
        var tipoIngreso = document.getElementById("tipoIngreso");
        var tipoSalida = document.getElementById("tipoSalida");
        var tipoPersona = document.getElementById("tipoPersona");
        var reglaTipoPersona = document.getElementById("reglaTipoPersona");
        var codigoCarnet = document.getElementById("codigoCarnet");
        var zonaCarnet = document.getElementById("zonaCarnetDigital");
        var estadoCodigo = document.getElementById("estadoCodigoCarnet");
        var botonValidar = document.getElementById("botonValidarCarnet");
        var botonCamara = document.getElementById("botonCamaraCarnet");
        var video = document.getElementById("videoCarnet");
        var selectorCamaraWrap = document.getElementById("selectorCamaraWrap");
        var selectorCamara = document.getElementById("selectorCamaraCarnet");
        if (!dni || !estado || !ficha || !identidad || !registrar) return;

        var consulta = 0;
        var fichaActivaVerificada = false;
        var codigoVerificado = false;
        var dniDelCodigo = "";
        var flujoCamara = 0;
        var streamCamara = null;
        var lectorCamara = null;
        var camaraActiva = false;
        var codigoDetectado = false;
        function detenerCamara() {
            flujoCamara++;
            if (streamCamara) streamCamara.getTracks().forEach(function (track) { track.stop(); });
            streamCamara = null;
            if (lectorCamara) { try { lectorCamara.reset(); } catch (e) {} }
            lectorCamara = null;
            camaraActiva = false;
            if (video) { video.pause(); video.srcObject = null; video.hidden = true; }
            if (selectorCamaraWrap) selectorCamaraWrap.hidden = true;
            if (botonCamara) botonCamara.innerHTML = '<i class="fa-solid fa-camera me-1"></i>Usar cámara';
        }
        function actualizarEstadoCodigo(texto, clase) {
            if (!estadoCodigo) return;
            estadoCodigo.className = "form-text mt-2 " + (clase || "");
            estadoCodigo.textContent = texto;
        }
        function validarCodigo(valor) {
            valor = (valor || "").trim();
            if (!valor) return;
            if (codigoCarnet) codigoCarnet.value = valor;
            codigoVerificado = false; dniDelCodigo = ""; actualizarBoton();
            actualizarEstadoCodigo("Validando el carné con el padrón institucional…", "text-primary fw-semibold");
            fetch("${ctx}/accesos-detalle?accion=buscarPorCodigoBarras&codigo=" + encodeURIComponent(valor), {
                headers: { "Accept": "application/json", "X-Requested-With": "fetch" }
            }).then(function (respuesta) {
                return respuesta.json().then(function (datos) { return { ok: respuesta.ok, datos: datos }; });
            }).then(function (resultado) {
                var alumno = resultado.datos;
                if (!resultado.ok || !alumno.encontrado || !alumno.matriculado) {
                    codigoCarnet.value = "";
                    actualizarEstadoCodigo(alumno.mensaje || "El código se leyó, pero no corresponde a un carné digital de AssisControl vigente. Usa el carné emitido desde el portal del alumno.", "text-danger fw-semibold");
                    return;
                }
                codigoCarnet.value = alumno.codigoCarnet;
                dniDelCodigo = alumno.dni;
                codigoVerificado = true;
                actualizarEstadoCodigo("Carné válido · " + alumno.apellido + ", " + alumno.nombre + " · Matrícula vigente. Confirma visualmente la identidad.", "text-success fw-semibold");
                if (dni.value !== alumno.dni) { dni.value = alumno.dni; dni.dispatchEvent(new Event("input", { bubbles: true })); }
                else if (!fichaActivaVerificada) dni.dispatchEvent(new Event("input", { bubbles: true }));
            }).catch(function () {
                codigoCarnet.value = "";
                actualizarEstadoCodigo("No se pudo validar el código con el padrón. Comprueba la conexión e inténtalo otra vez.", "text-danger fw-semibold");
            });
        }
        if (codigoCarnet) {
            codigoCarnet.addEventListener("keydown", function (event) {
                if (event.key === "Enter") { event.preventDefault(); validarCodigo(codigoCarnet.value); }
            });
            codigoCarnet.addEventListener("input", function () {
                codigoVerificado = false; dniDelCodigo = ""; actualizarBoton();
                if (!codigoCarnet.value.trim()) actualizarEstadoCodigo("Puedes escanear el código con un lector USB, usar la cámara o buscar manualmente por DNI.");
            });
        }
        if (botonValidar) botonValidar.addEventListener("click", function () { validarCodigo(codigoCarnet.value); });
        function abrirCamara(idDispositivo) {
            detenerCamara();
            if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
                actualizarEstadoCodigo("Este navegador no permite usar la cámara aquí. Abre el sistema en localhost o HTTPS y permite el acceso a la cámara.", "text-warning");
                return;
            }
            if (!window.ZXing || !ZXing.BrowserMultiFormatReader) {
                actualizarEstadoCodigo("No se cargó el lector de cámara. Actualiza la página y vuelve a intentarlo.", "text-warning");
                return;
            }
            var idFlujo = flujoCamara;
            codigoDetectado = false;
            video.hidden = false;
            video.setAttribute("playsinline", "playsinline");
            var pistas = new Map();
            pistas.set(ZXing.DecodeHintType.POSSIBLE_FORMATS, [ZXing.BarcodeFormat.CODE_128]);
            pistas.set(ZXing.DecodeHintType.TRY_HARDER, true);
            lectorCamara = new ZXing.BrowserMultiFormatReader(pistas, 250);
            camaraActiva = true;
            botonCamara.innerHTML = '<i class="fa-solid fa-stop me-1"></i>Detener cámara';
            actualizarEstadoCodigo("Solicitando permiso y preparando la cámara…", "text-primary");
            var videoConstraints = {
                audio: false,
                video: {
                    width: { ideal: 1280 },
                    height: { ideal: 720 },
                    facingMode: { ideal: "environment" }
                }
            };
            if (idDispositivo) {
                videoConstraints.video.deviceId = { exact: idDispositivo };
                delete videoConstraints.video.facingMode;
            }
            lectorCamara.decodeFromConstraints(videoConstraints, video, function (resultado, error) {
                if (idFlujo !== flujoCamara) return;
                if (resultado) {
                    var valor = typeof resultado.getText === "function" ? resultado.getText() : resultado.text;
                    if (valor) { codigoDetectado = true; detenerCamara(); validarCodigo(valor); }
                } else if (error && !(error instanceof ZXing.NotFoundException) && !(error instanceof ZXing.ChecksumException) && !(error instanceof ZXing.FormatException)) {
                    detenerCamara();
                    actualizarEstadoCodigo("La cámara se interrumpió. Revisa el permiso o selecciona otra cámara.", "text-warning");
                }
            }).then(function () {
                if (idFlujo === flujoCamara) {
                    actualizarEstadoCodigo("Cámara activa. Apunta a las barras del carné digital de AssisControl; si enfocas tu rostro no se detectará un código.", "text-primary fw-semibold");
                    cargarOpcionesCamara(idDispositivo, idFlujo);
                    window.setTimeout(function () {
                        if (idFlujo === flujoCamara && camaraActiva && !codigoDetectado) {
                            actualizarEstadoCodigo("La cámara está abierta pero aún no reconoce el código. Acerca y centra el carné de AssisControl, evita reflejos y mantén las barras enfocadas.", "text-warning fw-semibold");
                        }
                    }, 7000);
                }
            }).catch(function (error) {
                if (idFlujo !== flujoCamara) return;
                detenerCamara();
                var nombre = error && error.name;
                var mensaje = nombre === "NotAllowedError" || nombre === "PermissionDeniedError" || nombre === "SecurityError"
                    ? "El navegador bloqueó el permiso de cámara para este sitio. En la configuración del sitio, permite Cámara y vuelve a intentarlo."
                    : nombre === "NotFoundError" || nombre === "OverconstrainedError"
                        ? "No se encontró esa cámara. Selecciona otra o conecta una cámara web."
                        : nombre === "NotReadableError" || nombre === "TrackStartError"
                            ? "La cámara está ocupada por otra aplicación. Cierra Cámara, Teams, Zoom o el navegador que la esté usando y vuelve a intentarlo."
                            : "No se pudo abrir la cámara (" + (nombre || "error del dispositivo") + "). Comprueba los permisos del sitio y que ninguna otra aplicación esté usando la cámara.";
                actualizarEstadoCodigo(mensaje, "text-warning");
            });
        }
        function cargarOpcionesCamara(idDispositivo, idFlujo) {
            if (!selectorCamara || !navigator.mediaDevices || !navigator.mediaDevices.enumerateDevices || !window.ZXing || !ZXing.BrowserMultiFormatReader) return;
            var enumerador = new ZXing.BrowserMultiFormatReader();
            enumerador.listVideoInputDevices().then(function (dispositivos) {
                if (idFlujo !== flujoCamara || !dispositivos || !dispositivos.length) return;
                selectorCamara.innerHTML = "";
                dispositivos.forEach(function (dispositivo, indice) {
                    var opcion = document.createElement("option");
                    opcion.value = dispositivo.deviceId;
                    opcion.textContent = dispositivo.label || ("Cámara " + (indice + 1));
                    selectorCamara.appendChild(opcion);
                });
                var activa = idDispositivo;
                if (!activa && video.srcObject && video.srcObject.getVideoTracks().length) {
                    activa = video.srcObject.getVideoTracks()[0].getSettings().deviceId;
                }
                if (activa && dispositivos.some(function (d) { return d.deviceId === activa; })) selectorCamara.value = activa;
                if (selectorCamaraWrap) selectorCamaraWrap.hidden = dispositivos.length < 2;
                var camaraActiva = dispositivos.find(function (d) { return d.deviceId === activa; });
                var camaraFisica = dispositivos.find(function (d) { return !/droidcam|obs|virtual|lsvcam|bytecast/i.test(d.label || ""); });
                if (camaraActiva && /droidcam|obs|virtual|lsvcam|bytecast/i.test(camaraActiva.label || "") && camaraFisica && camaraFisica.deviceId !== activa) {
                    selectorCamara.value = camaraFisica.deviceId;
                    detenerCamara();
                    actualizarEstadoCodigo("Encontré una cámara virtual seleccionada. Cambiando a la cámara física del equipo…", "text-primary");
                    window.setTimeout(function () { abrirCamara(camaraFisica.deviceId); }, 700);
                }
            }).catch(function () {});
        }
        function prepararCamaras() {
            // Abrimos el dispositivo una sola vez: el permiso y el escaneo comparten el mismo flujo.
            abrirCamara(null);
        }
        if (selectorCamara) selectorCamara.addEventListener("change", function () {
            if (camaraActiva) {
                var dispositivo = selectorCamara.value;
                detenerCamara();
                window.setTimeout(function () { abrirCamara(dispositivo); }, 500);
            }
        });
        if (botonCamara) botonCamara.addEventListener("click", function () {
            if (camaraActiva) { detenerCamara(); actualizarEstadoCodigo("Cámara cerrada."); return; }
            prepararCamaras();
        });
        function reiniciarBusqueda() {
            consulta++;
            detenerCamara();
            if (codigoCarnet) codigoCarnet.value = "";
            codigoVerificado = false; dniDelCodigo = "";
            if (zonaCarnet) zonaCarnet.hidden = tipoPersona.value !== "ESTUDIANTE";
            fichaActivaVerificada = false;identidad.checked=false;identidad.disabled=true;ficha.hidden=true;actualizarBoton();
            dni.value="";estado.className="alert alert-info py-2 mb-2";
            estado.textContent=tipoPersona.value==="DOCENTE"?"Ingresa el DNI para comprobar que sea un docente activo.":"Ingresa los 8 dígitos para comprobar matrícula vigente.";
            document.getElementById("etiquetaDni").textContent=tipoPersona.value==="DOCENTE"?"DNI del docente":"DNI para comprobar matrícula";
            dni.placeholder=tipoPersona.value==="DOCENTE"?"Escribe o escanea el DNI del docente":"Escribe o escanea el DNI (8 dígitos)";
            reglaTipoPersona.textContent=tipoPersona.value==="DOCENTE"?"El DNI debe corresponder a una cuenta docente activa. Compara su carné con la persona presente.":"Para estudiantes, la ficha debe indicar “Matriculado vigente”. Si no aparece, figura pendiente o no matriculado, no registres el ingreso y deriva el caso a Administración.";
        }
        tipoPersona.addEventListener("change",reiniciarBusqueda);
        function actualizarBoton() {
            var tokenListo = !codigoCarnet || !codigoCarnet.value.trim() || (codigoVerificado && dniDelCodigo === dni.value);
            registrar.disabled = !fichaActivaVerificada || !identidad.checked || !tokenListo;
            var accion = tipoSalida && tipoSalida.checked ? "Registrar salida" : "Registrar ingreso autorizado";
            registrar.querySelector("span").textContent = registrar.disabled ? "Verifica matrícula y carné" : accion;
        }
        identidad.addEventListener("change", actualizarBoton);
        [tipoIngreso, tipoSalida].forEach(function (control) { if (control) control.addEventListener("change", actualizarBoton); });
        dni.addEventListener("input", function () {
            var valor = dni.value.replace(/\D/g, "").slice(0, 8);
            if (dni.value !== valor) dni.value = valor;
            if (codigoCarnet && codigoCarnet.value.trim() && dniDelCodigo && valor !== dniDelCodigo) {
                codigoVerificado = false; dniDelCodigo = ""; codigoCarnet.value = "";
                actualizarEstadoCodigo("El DNI cambió. Vuelve a escanear el carné o continúa con la búsqueda manual.", "text-warning");
            }
            var turno = ++consulta;
            fichaActivaVerificada = false;
            identidad.checked = false;
            identidad.disabled = true;
            actualizarBoton();
            ficha.hidden = true;
            ficha.classList.remove("is-error");

            if (valor.length !== 8) {
                estado.className = "alert alert-info py-2 mb-2";
                estado.textContent = valor.length ? "Completa los 8 dígitos para comprobar matrícula." : "Ingresa los 8 dígitos para comprobar matrícula vigente.";
                return;
            }

            estado.className = "alert alert-info py-2 mb-2";
            estado.textContent = "Comprobando el estado de matrícula en el padrón…";
            var accionConsulta=tipoPersona.value==="DOCENTE"?"buscarDocentePorDni":"buscarPorDni";
            fetch("${ctx}/accesos-detalle?accion="+accionConsulta+"&dni=" + encodeURIComponent(valor), {
                headers: { "Accept": "application/json", "X-Requested-With": "fetch" }
            }).then(function (respuesta) {
                return respuesta.json().then(function (datos) { return { ok: respuesta.ok, datos: datos }; });
            }).then(function (resultado) {
                if (turno !== consulta) return;
                if (!resultado.ok || !resultado.datos.encontrado) {
                    estado.className = "alert alert-danger py-2 mb-2 fw-semibold";
                    estado.textContent = "INGRESO NO AUTORIZADO: " + (resultado.datos.mensaje || "no hay una ficha activa con este DNI. No registres la entrada; deriva el caso a Administración.");
                    return;
                }
                var alumno = resultado.datos;
                if (tipoPersona.value==="ESTUDIANTE" && !alumno.matriculado) {
                    estado.className = "alert alert-danger py-2 mb-2 fw-semibold";
                    estado.textContent = "MATRÍCULA NO VIGENTE: " + (alumno.mensaje || "la ficha no está confirmada como matriculada. No registres el ingreso; deriva el caso a Administración.");
                    return;
                }
                document.getElementById("fichaDecision").textContent=tipoPersona.value==="DOCENTE"?"DOCENTE ACTIVO":"MATRÍCULA VIGENTE";
                document.getElementById("fichaNombre").textContent = alumno.apellido + ", " + alumno.nombre;
                document.getElementById("fichaCodigo").textContent = "DNI " + alumno.dni + (alumno.codigo?" · Código "+alumno.codigo:"");
                document.getElementById("fichaPrograma").textContent = tipoPersona.value==="DOCENTE"?"Personal docente autorizado":"";
                estado.className = "alert alert-success py-2 mb-2 fw-semibold";
                estado.textContent = tipoPersona.value==="DOCENTE"?"DOCENTE ACTIVO: compara el carné institucional con la persona presente.":"MATRÍCULA VIGENTE: compara la foto del carné con la persona presente.";
                ficha.hidden = false;
                fichaActivaVerificada = true;
                identidad.disabled = false;
                actualizarBoton();
            }).catch(function () {
                if (turno !== consulta) return;
                estado.className = "alert alert-warning py-2 mb-2";
                estado.textContent = "No se pudo comprobar el padrón; no registres el ingreso hasta confirmar la ficha.";
            });
        });
        if (zonaCarnet) zonaCarnet.hidden = tipoPersona.value !== "ESTUDIANTE";
        actualizarBoton();
    })();
</script>

<%@ include file="/WEB-INF/views/layout/scripts.jspf" %>
