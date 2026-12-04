<%@ include file="/WEB-INF/views/layout/head.jspf" %>
<c:set var="activo" value="estudiantes" />
<c:set var="esNuevo" value="${estudiante.idEstudiante == 0}" />
<%@ include file="/WEB-INF/views/layout/menu.jspf" %>

<div class="page-header">
    <div>
        <h3 class="page-title">Estudiantes</h3>
        <p class="page-subtitle">Comprueba quién tiene matrícula vigente. Solo Administración puede confirmar o cambiar el estado de matrícula.</p>
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb">
                <li class="breadcrumb-item"><a href="${ctx}/dashboard">Inicio</a></li>
                <li class="breadcrumb-item active" aria-current="page">Estudiantes</li>
            </ol>
        </nav>
    </div>
</div>

<div class="table-card">
    <div class="table-header">
        <span class="card-header-tabla">
            <i class="fa-solid fa-id-card text-primary me-2"></i>Padrón de estudiantes - IESTP Andrés Avelino Cáceres Dorregaray
        </span>
        <button type="button" class="btn btn-primary" id="btnNuevoEstudiante"
                data-bs-toggle="modal" data-bs-target="#modalEstudiante">
            <i class="fa-solid fa-plus me-1"></i>Nuevo estudiante
        </button>
    </div>

    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0 tabla-plantilla" id="tablaEstudiantes">
            <thead>
            <tr>
                <th>N°</th>
                <th>Código</th>
                <th>DNI</th>
                <th>Apellidos y Nombres</th>
                <th>Programa de Estudios</th>
                <th class="text-center">Semestre</th>
                <th>Turno</th>
                <th>Matrícula</th>
                <th class="text-end">Acción</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="e" items="${estudiantes}" varStatus="fila">
                <tr>
                    <td><c:out value="${fila.index + 1}" /></td>
                    <td><span class="producto-codigo"><c:out value="${e.codigo}" /></span></td>
                    <td><c:out value="${e.dni}" /></td>
                    <td><div class="fw-semibold text-wrap"><c:out value="${e.apellido}, ${e.nombre}" /></div></td>
                    <td><span class="unidad-tag"><c:out value="${e.carrera}" /></span></td>
                    <td class="text-center fw-bold"><c:out value="${e.semestre}" /></td>
                    <td><c:out value="${e.turno}" /></td>
                    <td>
                        <c:choose>
                            <c:when test="${e.estadoMatricula == 'MATRICULADO'}"><span class="badge rounded-pill bg-success-subtle text-success-emphasis">Matriculado vigente</span></c:when>
                            <c:when test="${e.estadoMatricula == 'NO_MATRICULADO'}"><span class="badge rounded-pill bg-danger-subtle text-danger-emphasis">No matriculado</span></c:when>
                            <c:otherwise><span class="badge rounded-pill bg-warning-subtle text-warning-emphasis">Por verificar</span></c:otherwise>
                        </c:choose>
                        <c:if test="${sessionScope.usuario.administrador}">
                            <form method="post" action="${ctx}/estudiantes" class="d-flex gap-1 mt-2">
                                <input type="hidden" name="_csrf" value="${sessionScope.csrf}">
                                <input type="hidden" name="accion" value="actualizarMatricula">
                                <input type="hidden" name="idEstudiante" value="${e.idEstudiante}">
                                <select class="form-select form-select-sm" name="estadoMatricula" aria-label="Estado de matrícula de ${fn:escapeXml(e.nombreCompleto)}">
                                    <option value="PENDIENTE" ${e.estadoMatricula == 'PENDIENTE' ? 'selected' : ''}>Por verificar</option>
                                    <option value="MATRICULADO" ${e.estadoMatricula == 'MATRICULADO' ? 'selected' : ''}>Matriculado</option>
                                    <option value="NO_MATRICULADO" ${e.estadoMatricula == 'NO_MATRICULADO' ? 'selected' : ''}>No matriculado</option>
                                </select>
                                <button type="submit" class="btn btn-sm btn-outline-primary" title="Guardar estado de matrícula"><i class="fa-solid fa-check"></i></button>
                            </form>
                        </c:if>
                    </td>
                    <td class="text-end">
                        <%-- Cada data-* se copia (app.js) al campo del modal con el mismo name:
                             data-id-estudiante -> name="idEstudiante", data-codigo -> name="codigo", etc. --%>
                        <button type="button" class="btn btn-accion btn-accion-primary btn-editar-estudiante"
                                data-bs-toggle="modal" data-bs-target="#modalEstudiante"
                                title="Editar estudiante"
                                data-id-estudiante="${e.idEstudiante}"
                                data-codigo="${fn:escapeXml(e.codigo)}"
                                data-dni="${fn:escapeXml(e.dni)}"
                                data-nombre="${fn:escapeXml(e.nombre)}"
                                data-apellido="${fn:escapeXml(e.apellido)}"
                                data-carrera="${fn:escapeXml(e.carrera)}"
                                data-semestre="${fn:escapeXml(e.semestre)}"
                                data-turno="${fn:escapeXml(e.turno)}">
                            <i class="fa-solid fa-pen-to-square"></i>
                        </button>
                        <form method="post" action="${ctx}/estudiantes" class="d-inline"
                              data-confirmar="¿Desactivar a ${fn:escapeXml(e.nombreCompleto)}?"
                              data-confirmar-tipo="peligro">
                            <input type="hidden" name="_csrf" value="${sessionScope.csrf}">
                            <input type="hidden" name="accion" value="eliminar">
                            <input type="hidden" name="id" value="${e.idEstudiante}">
                            <button type="submit" class="btn btn-accion btn-accion-danger" title="Desactivar estudiante">
                                <i class="fa-solid fa-trash"></i>
                            </button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty estudiantes}">
                <tr>
                    <td colspan="9">
                        <div class="empty-state">
                            <i class="fa-solid fa-user-slash"></i>
                            <span class="empty-state-titulo">Sin estudiantes registrados</span>
                            <span class="empty-state-texto">Agrega estudiantes al sistema usando el botón "Nuevo estudiante".</span>
                        </div>
                    </td>
                </tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<div class="modal fade" id="modalEstudiante" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content">
            <form method="post" action="${ctx}/estudiantes" autocomplete="off" data-cargando novalidate>
                <input type="hidden" name="_csrf" value="${sessionScope.csrf}">
                <input type="hidden" name="accion" value="guardar">
                <input type="hidden" name="idEstudiante" value="${estudiante.idEstudiante}">

                <div class="modal-header">
                    <h5 class="modal-title" id="modalEstudianteTitulo">
                        ${esNuevo ? 'Nuevo Estudiante' : 'Editar Estudiante'}
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Cerrar"></button>
                </div>

                <div class="modal-body">
                    <div class="alert alert-info py-2"><i class="fa-solid fa-circle-info me-1"></i>Las fichas nuevas quedan <strong>por verificar</strong>. Administración confirma la matrícula vigente después de revisar el padrón institucional.</div>
                    <div class="row g-3">
                        <div class="col-12 col-md-4">
                            <label for="campoCodigo" class="form-label">Código <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="campoCodigo" name="codigo"
                                   placeholder="Ej: EST-0004" maxlength="20"
                                   value="${fn:escapeXml(estudiante.codigo)}" required>
                        </div>
                        <div class="col-12 col-md-4">
                            <label for="campoDni" class="form-label">DNI <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="campoDni" name="dni"
                                   placeholder="Ej: 73423141" maxlength="8" pattern="\d{8}"
                                   inputmode="numeric" autocomplete="off" data-autocompletar-dni data-url="${ctx}/consulta-dni" data-nombre-objetivo="[name='nombre']" data-apellido-objetivo="[name='apellido']" data-estado-objetivo="#estadoConsultaDni"
                                   value="${fn:escapeXml(estudiante.dni)}" required aria-describedby="estadoConsultaDni">
                            <div id="estadoConsultaDni" class="form-text" aria-live="polite">Al completar los 8 dígitos, consultaremos Decolecta para completar nombres y apellidos.</div>
                        </div>
                        <div class="col-12 col-md-4">
                            <label for="campoTurno" class="form-label">Turno <span class="text-danger">*</span></label>
                            <select class="form-select" id="campoTurno" name="turno" required>
                                <option value="Mañana" ${estudiante.turno == 'Mañana' ? 'selected' : ''}>Mañana</option>
                                <option value="Tarde" ${estudiante.turno == 'Tarde' ? 'selected' : ''}>Tarde</option>
                                <option value="Noche" ${estudiante.turno == 'Noche' ? 'selected' : ''}>Noche</option>
                            </select>
                        </div>
                        <div class="col-12 col-md-6">
                            <label for="campoNombre" class="form-label">Nombres <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="campoNombre" name="nombre"
                                   pattern="[A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+([ '\u2019-][A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+)*" title="Usa solo letras, tildes, espacios, guiones o apóstrofes."
                                   placeholder="Ej: Anamaria" maxlength="100"
                                   value="${fn:escapeXml(estudiante.nombre)}" required>
                        </div>
                        <div class="col-12 col-md-6">
                            <label for="campoApellido" class="form-label">Apellidos <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="campoApellido" name="apellido"
                                   pattern="[A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+([ '\u2019-][A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+)*" title="Usa solo letras, tildes, espacios, guiones o apóstrofes."
                                   placeholder="Ej: Sanchez Baldeon" maxlength="100"
                                   value="${fn:escapeXml(estudiante.apellido)}" required>
                        </div>
                        <div class="col-12 col-md-8">
                            <label for="campoCarrera" class="form-label">Programa de Estudios <span class="text-danger">*</span></label>
                            <select class="form-select" id="campoCarrera" name="carrera" required>
                                <c:if test="${not empty estudiante.carrera and not programasEstudio.contains(estudiante.carrera)}">
                                    <option value="${fn:escapeXml(estudiante.carrera)}" selected>${fn:escapeXml(estudiante.carrera)} (registro anterior)</option>
                                </c:if>
                                <option value="" disabled ${empty estudiante.carrera ? 'selected' : ''}>Selecciona un programa</option>
                                <c:forEach var="programa" items="${programasEstudio}">
                                    <option value="${fn:escapeXml(programa)}" ${estudiante.carrera == programa ? 'selected' : ''}><c:out value="${programa}"/></option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="col-12 col-md-4">
                            <label for="campoSemestre" class="form-label">Semestre <span class="text-danger">*</span></label>
                            <select class="form-select" id="campoSemestre" name="semestre" required>
                                <option value="I" ${estudiante.semestre == 'I' ? 'selected' : ''}>I Semestre</option>
                                <option value="II" ${estudiante.semestre == 'II' ? 'selected' : ''}>II Semestre</option>
                                <option value="III" ${estudiante.semestre == 'III' ? 'selected' : ''}>III Semestre</option>
                                <option value="IV" ${estudiante.semestre == 'IV' ? 'selected' : ''}>IV Semestre</option>
                                <option value="V" ${estudiante.semestre == 'V' ? 'selected' : ''}>V Semestre</option>
                                <option value="VI" ${estudiante.semestre == 'VI' ? 'selected' : ''}>VI Semestre</option>
                            </select>
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-primary">
                        <i class="fa-solid fa-floppy-disk me-1"></i>Guardar estudiante
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<c:if test="${abrirModal}">
    <span class="d-none" data-modal-autoabrir="modalEstudiante"></span>
</c:if>

<script>
    (function () {
        var tituloModal = document.getElementById("modalEstudianteTitulo");
        var estadoDni = document.getElementById("estadoConsultaDni");

        document.getElementById("btnNuevoEstudiante").addEventListener("click", function () {
            tituloModal.textContent = "Nuevo Estudiante";
            estadoDni.textContent = "Al completar los 8 dígitos, se consultarán los nombres y apellidos.";
            estadoDni.classList.remove("text-danger", "text-success");
        });
        document.querySelectorAll(".btn-editar-estudiante").forEach(function (btn) {
            btn.addEventListener("click", function () {
                tituloModal.textContent = "Editar Estudiante";
            });
        });
    })();
</script>

<c:if test="${not empty estudiantes}">
    <script>
        function inicializarTablaEstudiantes() {
            if ($.fn.DataTable.isDataTable("#tablaEstudiantes")) {
                return;
            }
            $("#tablaEstudiantes").DataTable({
                language: DATATABLES_ES,
                pageLength: 10,
                lengthMenu: [10, 25, 50, 100],
                responsive: true,
                autoWidth: false,
                columnDefs: [{ orderable: false, targets: [0, 7] }]
            });
        }
        if (document.readyState === "loading") {
            document.addEventListener("DOMContentLoaded", inicializarTablaEstudiantes);
        } else {
            inicializarTablaEstudiantes();
        }
    </script>
</c:if>

<%@ include file="/WEB-INF/views/layout/scripts.jspf" %>
