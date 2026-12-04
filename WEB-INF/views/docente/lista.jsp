<%@ include file="/WEB-INF/views/layout/head.jspf" %>
<c:set var="activo" value="docentes" />
<c:set var="esNueva" value="${docente.idDocente == 0}" />
<%@ include file="/WEB-INF/views/layout/menu.jspf" %>

<div class="page-header">
    <div>
        <h3 class="page-title">Docentes</h3>
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb">
                <li class="breadcrumb-item"><a href="${ctx}/dashboard">Inicio</a></li>
                <li class="breadcrumb-item active" aria-current="page">Docentes</li>
            </ol>
        </nav>
    </div>
</div>

<div class="table-card">
    <div class="table-header">
        <span class="card-header-tabla"><i class="fa-solid fa-list text-primary me-2"></i>Lista de docentes</span>
        <button type="button" class="btn btn-primary" id="btnNuevoDocente"
                data-bs-toggle="modal" data-bs-target="#modalDocente">
            <i class="fa-solid fa-plus me-1"></i>Nuevo
        </button>
    </div>
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0 tabla-plantilla" id="tablaDocentes">
            <thead>
            <tr>
                <th>N°</th>
                <th>Nombre</th>
                <th>Apellido</th>
                <th>DNI</th>
                <th>Especialidad</th>
                <th>Teléfono</th>
                <th>Estado</th>
                <th class="text-end">Acción</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="d" items="${docentes}" varStatus="fila">
                <tr>
                    <td><c:out value="${fila.index + 1}" /></td>
                    <td><c:out value="${d.nombre}" /></td>
                    <td><c:out value="${d.apellido}" /></td>
                    <td><c:out value="${d.dni}" /></td>
                    <td><c:out value="${d.especialidad}" /></td>
                    <td><c:out value="${d.telefono}" /></td>
                    <td>
                        <c:choose>
                            <c:when test="${d.estado}">
                                <span class="badge badge-success">Activo</span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge badge-danger">Inactivo</span>
                            </c:otherwise>
                        </c:choose>
                    </td>
                    <td class="text-end">
                        <button type="button" class="btn btn-accion btn-accion-primary btn-editar-docente"
                                data-bs-toggle="modal" data-bs-target="#modalDocente"
                                data-id-docente="${d.idDocente}"
                                data-nombre="${fn:escapeXml(d.nombre)}"
                                data-apellido="${fn:escapeXml(d.apellido)}"
                                data-dni="${d.dni}"
                                data-especialidad="${fn:escapeXml(d.especialidad)}"
                                data-telefono="${fn:escapeXml(d.telefono)}">
                            <i class="fa-solid fa-pen-to-square"></i>
                        </button>
                        <form method="post" action="${ctx}/docentes" class="d-inline"
                              data-confirmar="¿Eliminar a ${fn:escapeXml(d.nombreCompleto)}?"
                              data-confirmar-tipo="peligro">
                            <input type="hidden" name="_csrf" value="${sessionScope.csrf}">
                            <input type="hidden" name="accion" value="eliminar">
                            <input type="hidden" name="id" value="${d.idDocente}">
                            <button type="submit" class="btn btn-accion btn-accion-danger">
                                <i class="fa-solid fa-trash"></i>
                            </button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty docentes}">
                <tr>
                    <td colspan="8">
                        <div class="empty-state">
                            <i class="fa-solid fa-chalkboard-user"></i>
                            <span class="empty-state-titulo">No hay registros</span>
                            <span class="empty-state-texto">Todavía no existen docentes registrados.</span>
                        </div>
                    </td>
                </tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<%-- Un solo modal para crear y editar, igual que en personas/lista.jsp --%>
<div class="modal fade" id="modalDocente" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <form method="post" action="${ctx}/docentes" autocomplete="off" data-cargando novalidate>
                <div class="modal-header">
                    <h5 class="modal-title" id="modalDocenteTitulo">${esNueva ? 'Nuevo docente' : 'Editar docente'}</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <input type="hidden" name="_csrf" value="${sessionScope.csrf}">
                    <input type="hidden" name="accion" value="guardar">
                    <input type="hidden" name="idDocente" value="${docente.idDocente}">

                    <div class="row g-3">
                        <div class="col-12 col-md-6">
                            <label class="form-label" for="nombre">Nombre</label>
                            <input type="text" class="form-control" id="nombre" name="nombre"
                                   pattern="[A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+([ '\u2019-][A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+)*" title="Usa solo letras, tildes, espacios, guiones o apóstrofes."
                                   pattern="[A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+([ '\u2019-][A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+)*" title="Usa solo letras, tildes, espacios, guiones o apóstrofes."
                                   pattern="[A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+([ '\u2019-][A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+)*" title="Usa solo letras, tildes, espacios, guiones o apóstrofes."
                                   value="${fn:escapeXml(docente.nombre)}" required>
                        </div>
                        <div class="col-12 col-md-6">
                            <label class="form-label" for="apellido">Apellido</label>
                            <input type="text" class="form-control" id="apellido" name="apellido"
                                   pattern="[A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+([ '\u2019-][A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+)*" title="Usa solo letras, tildes, espacios, guiones o apóstrofes."
                                   pattern="[A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+([ '\u2019-][A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+)*" title="Usa solo letras, tildes, espacios, guiones o apóstrofes."
                                   pattern="[A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+([ '\u2019-][A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+)*" title="Usa solo letras, tildes, espacios, guiones o apóstrofes."
                                   value="${fn:escapeXml(docente.apellido)}" required>
                        </div>
                        <div class="col-12 col-md-6">
                            <label class="form-label" for="dni">DNI</label>
                            <input type="text" class="form-control" id="dni" name="dni" maxlength="8" pattern="\d{8}" inputmode="numeric" autocomplete="off"
                                   data-autocompletar-dni data-url="${ctx}/consulta-dni" data-estado-objetivo="#estadoConsultaDniDocente" value="${fn:escapeXml(docente.dni)}" required>
                            <small id="estadoConsultaDniDocente" data-estado-dni class="form-text" aria-live="polite">Completa los 8 dígitos para autocompletar el nombre.</small>
                        </div>
                        <div class="col-12 col-md-6">
                            <label class="form-label" for="especialidad">Especialidad</label>
                            <input type="text" class="form-control" id="especialidad" name="especialidad"
                                   value="${fn:escapeXml(docente.especialidad)}" required>
                        </div>
                        <div class="col-12 col-md-6">
                            <label class="form-label" for="telefono">Teléfono</label>
                            <input type="text" class="form-control" id="telefono" name="telefono"
                                   value="${fn:escapeXml(docente.telefono)}" required>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-primary"><i class="fa-solid fa-floppy-disk me-1"></i>Guardar</button>
                </div>
            </form>
        </div>
    </div>
</div>

<c:if test="${abrirModal}">
    <span class="d-none" data-modal-autoabrir="modalDocente"></span>
</c:if>

<script>
    (function () {
        var tituloEl = document.getElementById("modalDocenteTitulo");

        document.getElementById("btnNuevoDocente").addEventListener("click", function () {
            tituloEl.textContent = "Nuevo docente";
        });

        document.querySelectorAll(".btn-editar-docente").forEach(function (boton) {
            boton.addEventListener("click", function () {
                tituloEl.textContent = "Editar docente";
            });
        });
    })();
</script>

<c:if test="${not empty docentes}">
    <script>
        function inicializarTablaDocentes() {
            $("#tablaDocentes").DataTable({
                language: DATATABLES_ES,
                pageLength: 10,
                lengthMenu: [10, 25, 50, 100],
                responsive: true,
                autoWidth: false,
                columnDefs: [
                    { orderable: false, targets: [0, 7] },
                    { responsivePriority: 1, targets: 1 },
                    { responsivePriority: 1, targets: 7 },
                    { responsivePriority: 2, targets: 2 },
                    { responsivePriority: 3, targets: 4 },
                    { responsivePriority: 4, targets: 3 },
                    { responsivePriority: 5, targets: 5 },
                    { responsivePriority: 6, targets: 6 },
                    { responsivePriority: 7, targets: 0 }
                ]
            });
        }

        if (document.readyState === "loading") {
            document.addEventListener("DOMContentLoaded", inicializarTablaDocentes);
        } else {
            inicializarTablaDocentes();
        }
    </script>
</c:if>

<%@ include file="/WEB-INF/views/layout/scripts.jspf" %>
