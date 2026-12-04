<%@ include file="/WEB-INF/views/layout/head.jspf" %>
<c:set var="activo" value="ventas" />
<%@ include file="/WEB-INF/views/layout/menu.jspf" %>

<div class="page-header d-flex justify-content-between align-items-center mb-4">
    <div>
        <h3 class="page-title mb-1 fw-bold">Ventas</h3>
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0">
                <li class="breadcrumb-item"><a href="${ctx}/dashboard">Inicio</a></li>
                <li class="breadcrumb-item active" aria-current="page">Ventas</li>
            </ol>
        </nav>
    </div>
    <a href="${ctx}/ventas?accion=pos" class="btn btn-primary d-flex align-items-center gap-2"
       style="background-color:#9a3854;border-color:#9a3854;">
        <i class="fa-solid fa-plus"></i> Nueva Venta
    </a>
</div>

<%-- ============================================================
     KPI DEL DÍA
     ============================================================ --%>
<div class="row g-3 mb-4">

    <div class="col-12 col-sm-6 col-xl-3">
        <div class="card border-0 shadow-sm rounded-4 h-100 p-3">
            <div class="d-flex align-items-center gap-3">
                <div class="rounded-3 p-3 d-flex align-items-center justify-content-center"
                     style="background-color:#fde3e8;color:#9a3854;width:50px;height:50px;">
                    <i class="fa-solid fa-cash-register fs-5"></i>
                </div>
                <div>
                    <div class="text-muted small fw-semibold">Ventas del Día</div>
                    <div class="fs-4 fw-bold text-dark"><c:out value="${resumen.totalMontoFormateado}"/></div>
                </div>
            </div>
        </div>
    </div>

    <div class="col-12 col-sm-6 col-xl-3">
        <div class="card border-0 shadow-sm rounded-4 h-100 p-3">
            <div class="d-flex align-items-center gap-3">
                <div class="rounded-3 p-3 d-flex align-items-center justify-content-center"
                     style="background-color:#e8f4fd;color:#299cdb;width:50px;height:50px;">
                    <i class="fa-solid fa-receipt fs-5"></i>
                </div>
                <div>
                    <div class="text-muted small fw-semibold">Tickets Emitidos</div>
                    <div class="fs-4 fw-bold text-dark"><c:out value="${resumen.totalTickets}"/></div>
                </div>
            </div>
        </div>
    </div>

    <div class="col-12 col-sm-6 col-xl-3">
        <div class="card border-0 shadow-sm rounded-4 h-100 p-3">
            <div class="d-flex align-items-center gap-3">
                <div class="rounded-3 p-3 d-flex align-items-center justify-content-center"
                     style="background-color:#f0fdf4;color:#16a34a;width:50px;height:50px;">
                    <i class="fa-solid fa-percent fs-5"></i>
                </div>
                <div>
                    <div class="text-muted small fw-semibold">IGV del Día</div>
                    <div class="fs-4 fw-bold text-dark">S/ <c:out value="${resumen.totalIgv}"/></div>
                </div>
            </div>
        </div>
    </div>

    <div class="col-12 col-sm-6 col-xl-3">
        <div class="card border-0 shadow-sm rounded-4 h-100 p-3">
            <div class="d-flex align-items-center gap-3">
                <div class="rounded-3 p-3 d-flex align-items-center justify-content-center"
                     style="background-color:#fffbeb;color:#d97706;width:50px;height:50px;">
                    <i class="fa-solid fa-coins fs-5"></i>
                </div>
                <div>
                    <div class="text-muted small fw-semibold">Subtotal Neto</div>
                    <div class="fs-4 fw-bold text-dark">S/ <c:out value="${resumen.totalSubtotal}"/></div>
                </div>
            </div>
        </div>
    </div>
</div>

<%-- ============================================================
     TABLA HISTORIAL DE VENTAS
     ============================================================ --%>
<div class="card border-0 shadow-sm rounded-4">
    <div class="card-header bg-white border-0 py-3 px-4 d-flex justify-content-between align-items-center">
        <span class="fw-semibold"><i class="fa-solid fa-list me-2 text-primary"></i>Historial de Ventas</span>
        <%-- Filtro rápido por estado --%>
        <form method="get" action="${ctx}/ventas" class="d-flex gap-2 align-items-center">
            <select name="estado" class="form-select form-select-sm" style="width:160px;"
                    onchange="this.form.submit()" id="filtroEstado">
                <option value="" ${empty filtroEstado ? 'selected' : ''}>Todos los estados</option>
                <option value="COMPLETADA" ${'COMPLETADA' == filtroEstado ? 'selected' : ''}>Completadas</option>
                <option value="ANULADA"    ${'ANULADA'   == filtroEstado ? 'selected' : ''}>Anuladas</option>
            </select>
        </form>
    </div>
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0" id="tablaVentas">
                <thead class="table-light">
                <tr>
                    <th class="ps-4">N° Comprobante</th>
                    <th>Tipo</th>
                    <th>Cliente</th>
                    <th>Método</th>
                    <th class="text-end">Subtotal</th>
                    <th class="text-end">IGV</th>
                    <th class="text-end">Total</th>
                    <th class="text-center">Estado</th>
                    <th>Cajero</th>
                    <th>Fecha</th>
                    <th class="text-center pe-4">Acción</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="v" items="${ventas}">
                    <tr class="${v.anulada ? 'table-danger bg-opacity-25' : ''}">
                        <td class="ps-4 fw-semibold" style="font-family:monospace;font-size:0.82rem;">
                            <c:out value="${v.numeroComprobante}"/>
                        </td>
                        <td>
                            <span class="badge rounded-pill
                                ${v.tipoComprobante == 'FACTURA' ? 'bg-primary' :
                                  v.tipoComprobante == 'BOLETA'  ? 'bg-info text-dark' : 'bg-secondary'}">
                                <c:out value="${v.tipoComprobante}"/>
                            </span>
                        </td>
                        <td>
                            <div class="fw-semibold small"><c:out value="${not empty v.clienteNombre ? v.clienteNombre : 'Consumidor final'}"/></div>
                            <c:if test="${not empty v.clienteDoc}">
                                <div class="text-muted" style="font-size:0.78rem;"><c:out value="${v.clienteDoc}"/></div>
                            </c:if>
                        </td>
                        <td>
                            <span class="badge rounded-pill
                                ${v.metodoPago == 'EFECTIVO'      ? 'bg-success' :
                                  v.metodoPago == 'TARJETA'       ? 'bg-warning text-dark' : 'bg-info text-dark'}">
                                <i class="fa-solid
                                    ${v.metodoPago == 'EFECTIVO' ? 'fa-money-bill-wave' :
                                      v.metodoPago == 'TARJETA'  ? 'fa-credit-card'    : 'fa-building-columns'} me-1"></i>
                                <c:out value="${v.metodoPago}"/>
                            </span>
                        </td>
                        <td class="text-end text-muted small">S/ <c:out value="${v.subtotal}"/></td>
                        <td class="text-end text-muted small">S/ <c:out value="${v.igv}"/></td>
                        <td class="text-end fw-bold">S/ <c:out value="${v.total}"/></td>
                        <td class="text-center">
                            <span class="badge rounded-pill ${v.anulada ? 'bg-danger' : 'bg-success'}">
                                <c:out value="${v.estado}"/>
                            </span>
                        </td>
                        <td class="small text-muted"><c:out value="${v.usuarioNombre}"/></td>
                        <td class="small text-nowrap"><c:out value="${v.fechaFormateada}"/></td>
                        <td class="text-center pe-4">
                            <c:if test="${!v.anulada}">
                                <form method="post" action="${ctx}/ventas" class="d-inline"
                                      data-confirmar="¿Anular la venta ${fn:escapeXml(v.numeroComprobante)}? El stock será restaurado."
                                      data-confirmar-tipo="peligro">
                                    <input type="hidden" name="_csrf"  value="${sessionScope.csrf}">
                                    <input type="hidden" name="accion" value="anular">
                                    <input type="hidden" name="id"     value="${v.id}">
                                    <button type="submit" class="btn btn-sm btn-outline-danger rounded-3"
                                            title="Anular venta">
                                        <i class="fa-solid fa-ban me-1"></i>Anular
                                    </button>
                                </form>
                            </c:if>
                        </td>
                    </tr>
                </c:forEach>
                <c:if test="${empty ventas}">
                    <tr>
                        <td colspan="11">
                            <div class="text-center py-5 text-muted">
                                <i class="fa-solid fa-receipt fa-3x mb-3 d-block opacity-25"></i>
                                <span class="fw-semibold">Sin ventas registradas</span><br>
                                <small>Haz clic en "Nueva Venta" para registrar la primera.</small>
                            </div>
                        </td>
                    </tr>
                </c:if>
                </tbody>
            </table>
        </div>
    </div>
</div>

<c:if test="${not empty ventas}">
<script>
    (function () {
        if (!window.jQuery || !$.fn.dataTable) return;
        if ($.fn.DataTable.isDataTable("#tablaVentas")) return;
        $("#tablaVentas").DataTable({
            responsive: true,
            autoWidth: false,
            pageLength: 15,
            order: [[9, "desc"]],
            language: {
                search: "Buscar:",
                searchPlaceholder: "Comprobante, cliente...",
                lengthMenu: "Mostrar _MENU_ registros",
                info: "Mostrando _START_ a _END_ de _TOTAL_ registros",
                infoEmpty: "Sin registros",
                zeroRecords: "No se encontraron ventas",
                paginate: { first:"Primero", previous:"Anterior", next:"Siguiente", last:"Último" }
            }
        });
    })();
</script>
</c:if>

<%@ include file="/WEB-INF/views/layout/scripts.jspf" %>
