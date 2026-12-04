<%@ include file="/WEB-INF/views/layout/head.jspf" %>
<c:set var="activo" value="asistencias" />
<%@ include file="/WEB-INF/views/layout/menu.jspf" %>

<div class="page-header d-flex justify-content-between align-items-center flex-wrap gap-2">
    <div>
        <h3 class="page-title">Control de Asistencias</h3>
        <p class="page-subtitle">Registra ingresos y salidas y consulta los movimientos del instituto.</p>
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb">
                <li class="breadcrumb-item"><a href="${ctx}/dashboard">Inicio</a></li>
                <li class="breadcrumb-item active" aria-current="page">Asistencias</li>
            </ol>
        </nav>
    </div>
    <a href="${ctx}/accesos-detalle?accion=nuevo" class="btn btn-primary">
        <i class="fa-solid fa-id-card me-1"></i>Marcar ingreso / salida
    </a>
</div>

<div class="row g-3 mb-4">
    <div class="col-12 col-sm-4">
        <div class="card card-stat card-stat--primary h-100">
            <div class="card-body d-flex align-items-center gap-3">
                <span class="card-stat-icono"><i class="fa-solid fa-clipboard-user fs-5"></i></span>
                <div>
                    <div class="card-stat-valor"><c:out value="${resumen.totalAccesos}" /></div>
                    <div class="card-stat-etiqueta">Registros hoy</div>
                </div>
            </div>
            <div class="card-stat-acento"><span></span></div>
        </div>
    </div>
    <div class="col-12 col-sm-4">
        <div class="card card-stat card-stat--success h-100">
            <div class="card-body d-flex align-items-center gap-3">
                <span class="card-stat-icono"><i class="fa-solid fa-right-to-bracket fs-5"></i></span>
                <div>
                    <div class="card-stat-valor"><c:out value="${resumen.totalIngresos}" /></div>
                    <div class="card-stat-etiqueta">Ingresos hoy</div>
                </div>
            </div>
            <div class="card-stat-acento"><span></span></div>
        </div>
    </div>
    <div class="col-12 col-sm-4">
        <div class="card card-stat card-stat--warning h-100">
            <div class="card-body d-flex align-items-center gap-3">
                <span class="card-stat-icono"><i class="fa-solid fa-right-from-bracket fs-5"></i></span>
                <div>
                    <div class="card-stat-valor"><c:out value="${resumen.totalSalidas}" /></div>
                    <div class="card-stat-etiqueta">Salidas hoy</div>
                </div>
            </div>
            <div class="card-stat-acento"><span></span></div>
        </div>
    </div>
</div>

<div class="table-card">
    <div class="table-header">
        <span class="card-header-tabla"><i class="fa-solid fa-list text-primary me-2"></i>Historial de ingresos y salidas</span>
        <form method="get" action="${ctx}/accesos-detalle" class="d-flex gap-2 align-items-center">
            <select name="estado" class="form-select form-select-sm" style="width:170px;" onchange="this.form.submit()">
                <option value="" ${empty filtroEstado ? 'selected' : ''}>Todos los estados</option>
                <option value="COMPLETADO" ${filtroEstado == 'COMPLETADO' ? 'selected' : ''}>Completados</option>
                <option value="ANULADO" ${filtroEstado == 'ANULADO' ? 'selected' : ''}>Anulados</option>
            </select>
        </form>
    </div>
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0 tabla-plantilla" id="tablaAccesos">
            <thead>
            <tr>
                <th>Fecha y hora</th>
                <th>Tipo</th>
                <th>DNI</th>
                <th>Persona</th>
                <th>Programa / especialidad</th>
                <th>Observación</th>
                <th>Registrado por</th>
                <th class="text-center">Estado</th>
                <th class="text-end">Acción</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="a" items="${accesos}">
                <tr class="${a.anulado ? 'text-muted' : ''}">
                    <td class="text-nowrap small" data-order="${a.fechaRegistro}"><c:out value="${a.fechaFormateada}" /></td>
                    <td>
                        <span class="badge rounded-pill ${a.tipoAcceso == 'INGRESO' ? 'bg-success' : 'bg-warning text-dark'}">
                            <c:out value="${a.tipoAcceso}" />
                        </span>
                    </td>
                    <td><c:out value="${a.dniEstudiante}" /></td>
                    <td>
                        <span class="badge rounded-pill ${a.tipoPersona eq 'DOCENTE' ? 'bg-info text-dark' : 'bg-primary'}"><c:out value="${a.tipoPersona eq 'DOCENTE' ? 'Docente' : 'Estudiante'}" /></span>
                        <div class="fw-semibold"><c:out value="${a.estudianteNombre}" /></div>
                        <div class="text-muted small"><c:out value="${a.estudianteCodigo}" /></div>
                    </td>
                    <td class="small"><c:out value="${a.estudianteCarrera}" /></td>
                    <td class="small"><c:out value="${a.observacion}" /></td>
                    <td class="small"><c:out value="${a.usuarioNombre}" /></td>
                    <td class="text-center">
                        <span class="badge rounded-pill ${a.anulado ? 'bg-danger' : 'bg-primary'}"><c:out value="${a.estado}" /></span>
                    </td>
                    <td class="text-end">
                        <c:if test="${!a.anulado}">
                            <form method="post" action="${ctx}/accesos-detalle" class="d-inline"
                                  data-confirmar="¿Anular este registro de ${fn:escapeXml(a.estudianteNombre)}?"
                                  data-confirmar-tipo="peligro">
                                <input type="hidden" name="_csrf" value="${sessionScope.csrf}">
                                <input type="hidden" name="accion" value="anular">
                                <input type="hidden" name="id" value="${a.id}">
                                <button type="submit" class="btn btn-accion btn-accion-danger" title="Anular registro">
                                    <i class="fa-solid fa-ban"></i>
                                </button>
                            </form>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty accesos}">
                <tr>
                    <td colspan="9">
                        <div class="empty-state">
                            <i class="fa-solid fa-clipboard-user"></i>
                            <span class="empty-state-titulo">Sin registros</span>
                            <span class="empty-state-texto">Usa "Marcar ingreso / salida" para registrar el primero.</span>
                        </div>
                    </td>
                </tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<c:if test="${not empty accesos}">
    <script>
        function inicializarTablaAccesos() {
            if ($.fn.DataTable.isDataTable("#tablaAccesos")) {
                return;
            }
            $("#tablaAccesos").DataTable({
                language: DATATABLES_ES,
                pageLength: 15,
                responsive: true,
                autoWidth: false,
                order: [[0, "desc"]],
                columnDefs: [{ orderable: false, targets: [8] }]
            });
        }
        if (document.readyState === "loading") {
            document.addEventListener("DOMContentLoaded", inicializarTablaAccesos);
        } else {
            inicializarTablaAccesos();
        }
    </script>
</c:if>

<%@ include file="/WEB-INF/views/layout/scripts.jspf" %>
