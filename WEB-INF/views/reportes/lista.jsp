<%@ include file="/WEB-INF/views/layout/head.jspf" %>
<c:set var="activo" value="estudiantes" />
<c:set var="esNuevo" value="${estudiante.idEstudiante == 0}" />
<%@ include file="/WEB-INF/views/layout/menu.jspf" %>

<div class="page-header">
    <div>
        <h3 class="page-title">Estudiantes y Accesos</h3>
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb">
                <li class="breadcrumb-item"><a href="${ctx}/dashboard">Inicio</a></li>
                <li class="breadcrumb-item active" aria-current="page">Estudiantes</li>
            </ol>
        </nav>
    </div>
</div>

<!-- ===========================================================================
RESUMEN DE ASISTENCIAS Y ACCESOS (4 Tarjetas Estadísticas KPI)
=========================================================================== -->
<div class="row g-3 mb-4">
    <!-- Total de Estudiantes -->
    <div class="col-12 col-sm-6 col-xl-3">
        <div class="card card-stat card-stat--primary h-100">
            <div class="card-body d-flex align-items-center gap-3">
                <span class="card-stat-icono">
                    <i class="fa-solid fa-user-graduate fs-5"></i>
                </span>
                <div>
                    <div class="card-stat-valor"><c:out value="${resumen.totalEstudiantes}" /></div>
                    <div class="card-stat-etiqueta">Total estudiantes</div>
                </div>
            </div>
            <div class="card-stat-acento"><span></span></div>
        </div>
    </div>

    <!-- Ingresos Hoy -->
    <div class="col-12 col-sm-6 col-xl-3">
        <div class="card card-stat card-stat--success h-100">
            <div class="card-body d-flex align-items-center gap-3">
                <span class="card-stat-icono">
                    <i class="fa-solid fa-right-to-bracket fs-5"></i>
                </span>
                <div>
                    <div class="card-stat-valor"><c:out value="${resumen.ingresosHoy}" /></div>
                    <div class="card-stat-etiqueta">Ingresos hoy</div>
                </div>
            </div>
            <div class="card-stat-acento"><span></span></div>
        </div>
    </div>

    <!-- Salidas Registradas -->
    <div class="col-12 col-sm-6 col-xl-3">
        <div class="card card-stat card-stat--warning h-100">
            <div class="card-body d-flex align-items-center gap-3">
                <span class="card-stat-icono">
                    <i class="fa-solid fa-right-from-bracket fs-5"></i>
                </span>
                <div>
                    <div class="card-stat-valor"><c:out value="${resumen.salidasHoy}" /></div>
                    <div class="card-stat-etiqueta">Salidas registradas</div>
                </div>
            </div>
            <div class="card-stat-acento"><span></span></div>
        </div>
    </div>

    <!-- Accesos Pendientes / Dentro -->
    <div class="col-12 col-sm-6 col-xl-3">
        <div class="card card-stat card-stat--info h-100">
            <div class="card-body d-flex align-items-center gap-3">
                <span class="card-stat-icono">
                    <i class="fa-solid fa-building-user fs-5"></i>
                </span>
                <div>
                    <div class="card-stat-valor"><c:out value="${resumen.dentroInstituto}" /></div>
                    <div class="card-stat-etiqueta">Personas en el IESTP</div>
                </div>
            </div>
            <div class="card-stat-acento"><span></span></div>
        </div>
    </div>
</div>

<!-- ===========================================================================
TABLA DE ESTUDIANTES / ACCESOS
=========================================================================== -->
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
                <th>DNI</th>
                <th>Apellidos y Nombres</th>
                <th>Programa de Estudios</th>
                <th class="text-center">Semestre</th>
                <th class="text-center">Estado</th>
                <th class="text-end">Acción</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="e" items="${estudiantes}" varStatus="fila">
                <tr>
                    <td><c:out value="${fila.index + 1}" /></td>
                    <td><span class="producto-codigo"><c:out value="${e.dni}" /></span></td>
                    <td>
                        <div class="fw-semibold text-wrap"><c:out value="${e.apellido}, ${e.nombre}" /></div>
                        <c:if test="${not empty e.correo}">
                            <div class="text-muted small"><c:out value="${e.correo}" /></div>
                        </c:if>
                    </td>
                    <td><span class="unidad-tag">Diseño y Programación Web</span></td>
                    <td class="text-center fw-bold"><c:out value="${e.semestre}" />° Semestre</td>
                    <td class="text-center">
                        <c:choose>
                            <c:when test="${e.activo}">
                                <span class="badge-stock badge-stock--normal">Habilitado</span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge-stock badge-stock--agotado">Inactivo</span>
                            </c:otherwise>
                        </c:choose>
                    </td>
                    <td class="text-end">
                        <button type="button" class="btn btn-accion btn-accion-primary btn-editar-estudiante"
                                data-bs-toggle="modal" data-bs-target="#modalEstudiante"
                                title="Editar estudiante"
                                data-id="${e.idEstudiante}"
                                data-dni="${fn:escapeXml(e.dni)}"
                                data-nombre="${fn:escapeXml(e.nombre)}"
                                data-apellido="${fn:escapeXml(e.apellido)}"
                                data-semestre="${e.semestre}"
                                data-correo="${fn:escapeXml(e.correo)}">
                            <i class="fa-solid fa-pen-to-square"></i>
                        </button>
                        <form method="post" action="${ctx}/estudiantes" class="d-inline"
                              data-confirmar="¿Desactivar acceso a ${fn:escapeXml(e.nombre)}?"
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
                    <td colspan="7">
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

<!-- ===========================================================================
MODAL DE CREACIÓN Y EDICIÓN DE ESTUDIANTE
=========================================================================== -->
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
                    <div class="row g-3">
                        <div class="col-12 col-md-4">
                            <label for="campoDni" class="form-label">DNI <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="campoDni" name="dni"
                                   placeholder="Ej: 73423141" maxlength="8" pattern="\d{8}"
                                   value="${fn:escapeXml(estudiante.dni)}" required>
                        </div>
                        <div class="col-12 col-md-4">
                            <label for="campoNombre" class="form-label">Nombre <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="campoNombre" name="nombre"
                                   pattern="[A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+([ '\u2019-][A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+)*" title="Usa solo letras, tildes, espacios, guiones o apóstrofes."
                                   pattern="[A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+([ '\u2019-][A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+)*" title="Usa solo letras, tildes, espacios, guiones o apóstrofes."
                                   pattern="[A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+([ '\u2019-][A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+)*" title="Usa solo letras, tildes, espacios, guiones o apóstrofes."
                                   placeholder="Ej: Anamaria" maxlength="100"
                                   value="${fn:escapeXml(estudiante.nombre)}" required>
                        </div>
                        <div class="col-12 col-md-4">
                            <label for="campoApellido" class="form-label">Apellidos <span class="text-danger">*</span></label>
                            <input type="text" class="form-control" id="campoApellido" name="apellido"
                                   pattern="[A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+([ '\u2019-][A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+)*" title="Usa solo letras, tildes, espacios, guiones o apóstrofes."
                                   pattern="[A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+([ '\u2019-][A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+)*" title="Usa solo letras, tildes, espacios, guiones o apóstrofes."
                                   pattern="[A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+([ '\u2019-][A-Za-zÁÉÍÓÚÜÑáéíóúüñÀ-ÿ]+)*" title="Usa solo letras, tildes, espacios, guiones o apóstrofes."
                                   placeholder="Ej: Sanchez Baldeon" maxlength="100"
                                   value="${fn:escapeXml(estudiante.apellido)}" required>
                        </div>

                        <div class="col-12 col-md-6">
                            <label for="campoPrograma" class="form-label">Programa de Estudios <span class="text-danger">*</span></label>
                            <select class="form-select" id="campoPrograma" name="programa" required>
                                <option value="Web" selected>Diseño y Programación Web</option>
                                <option value="Computacion">Arquitectura de Plataformas y TI</option>
                            </select>
                        </div>

                        <div class="col-12 col-md-6">
                            <label for="campoSemestre" class="form-label">Semestre Académico <span class="text-danger">*</span></label>
                            <select class="form-select" id="campoSemestre" name="semestre" required>
                                <option value="I" ${estudiante.semestre == 'I' ? 'selected' : ''}>I Semestre</option>
                                <option value="II" ${estudiante.semestre == 'II' ? 'selected' : ''}>II Semestre</option>
                                <option value="III" ${estudiante.semestre == 'III' ? 'selected' : ''}>III Semestre</option>
                                <option value="IV" ${estudiante.semestre == 'IV' ? 'selected' : ''}>IV Semestre</option>
                                <option value="V" ${estudiante.semestre == 'V' ? 'selected' : ''}>V Semestre</option>
                                <option value="VI" ${estudiante.semestre == 'VI' ? 'selected' : ''}>VI Semestre</option>
                            </select>
                        </div>

                        <div class="col-12">
                            <label for="campoCorreo" class="form-label">Correo Institucional</label>
                            <input type="email" class="form-control" id="campoCorreo" name="correo"
                                   placeholder="73423141@institutocajas.edu.pe" maxlength="150"
                                   value="${fn:escapeXml(estudiante.correo)}">
                        </div>
                    </div>
                </div>

                <div class="modal-footer">
                    <button type="button" class="btn btn-light" data-bs-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-primary" id="btnGuardarEstudiante">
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
        var btnNuevo = document.getElementById("btnNuevoEstudiante");
        if (btnNuevo && tituloModal) {
            btnNuevo.addEventListener("click", function () {
                tituloModal.textContent = "Nuevo Estudiante";
            });
        }
        document.querySelectorAll(".btn-editar-estudiante").forEach(function (btn) {
            btn.addEventListener("click", function () {
                if (tituloModal) {
                    tituloModal.textContent = "Editar Estudiante";
                }
            });
        });
    })();
</script>

<c:if test="${not empty estudiantes}">
    <script>
        function inicializarTablaEstudiantes() {
            if (!window.jQuery || !$.fn.dataTable) {
                return;
            }
            if ($.fn.DataTable.isDataTable("#tablaEstudiantes")) {
                return;
            }
            $("#tablaEstudiantes").DataTable({
                responsive: true,
                autoWidth: false,
                pageLength: 10,
                lengthMenu: [[10, 25, 50, -1], [10, 25, 50, "Todos"]],
                order: [[1, "asc"]],
                language: {
                    search: "Buscar:",
                    searchPlaceholder: "Buscar por DNI, nombre...",
                    lengthMenu: "Mostrar _MENU_ registros por página",
                    info: "Mostrando de _START_ a _END_ de _TOTAL_ registros",
                    infoEmpty: "Mostrando 0 registros",
                    infoFiltered: "(filtrado de _MAX_ registros en total)",
                    zeroRecords: "No se encontraron estudiantes coincidentes",
                    paginate: {
                        first: "Primero",
                        previous: "Anterior",
                        next: "Siguiente",
                        last: "Último"
                    }
                }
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
