<%@ include file="/WEB-INF/views/layout/head.jspf" %>
<c:set var="activo" value="equipos" />
<%@ include file="/WEB-INF/views/layout/menu.jspf" %>

<div class="page-header">
    <div>
        <h3 class="page-title">Equipos y recursos</h3>
        <p class="page-subtitle">Controla el inventario, las existencias y la disponibilidad.</p>
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb">
                <li class="breadcrumb-item"><a href="${ctx}/dashboard">Inicio</a></li>
                <li class="breadcrumb-item active" aria-current="page">Equipos</li>
            </ol>
        </nav>
    </div>
</div>

<div class="row g-3 mb-4">
    <div class="col-12 col-sm-4">
        <div class="card card-stat card-stat--primary h-100">
            <div class="card-body d-flex align-items-center gap-3">
                <span class="card-stat-icono"><i class="fa-solid fa-laptop fs-5"></i></span>
                <div>
                    <div class="card-stat-valor"><c:out value="${resumen.totalRecursos}" /></div>
                    <div class="card-stat-etiqueta">Equipos registrados</div>
                </div>
            </div>
            <div class="card-stat-acento"><span></span></div>
        </div>
    </div>
    <div class="col-12 col-sm-4">
        <div class="card card-stat card-stat--success h-100">
            <div class="card-body d-flex align-items-center gap-3">
                <span class="card-stat-icono"><i class="fa-solid fa-boxes-stacked fs-5"></i></span>
                <div>
                    <div class="card-stat-valor"><c:out value="${resumen.stockTotal}" /></div>
                    <div class="card-stat-etiqueta">Unidades disponibles</div>
                </div>
            </div>
            <div class="card-stat-acento"><span></span></div>
        </div>
    </div>
    <div class="col-12 col-sm-4">
        <div class="card card-stat card-stat--danger h-100">
            <div class="card-body d-flex align-items-center gap-3">
                <span class="card-stat-icono"><i class="fa-solid fa-triangle-exclamation fs-5"></i></span>
                <div>
                    <div class="card-stat-valor"><c:out value="${resumen.agotados}" /></div>
                    <div class="card-stat-etiqueta">Sin unidades</div>
                </div>
            </div>
            <div class="card-stat-acento"><span></span></div>
        </div>
    </div>
</div>

<div class="table-card">
    <div class="table-header">
        <span class="card-header-tabla"><i class="fa-solid fa-list text-primary me-2"></i>Lista de equipos</span>
        <button type="button" class="btn btn-primary" id="btnNuevoEquipo"
                data-bs-toggle="modal" data-bs-target="#modalEquipo">
            <i class="fa-solid fa-plus me-1"></i>Nuevo equipo
        </button>
    </div>
    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0 tabla-plantilla" id="tablaEquipos">
            <thead>
            <tr>
                <th>Código</th>
                <th>Nombre</th>
                <th>Categoría</th>
                <th>Descripción</th>
                <th class="text-center">Cantidad</th>
                <th class="text-center">Estado</th>
                <th class="text-end">Acción</th>
            </tr>
            </thead>
            <tbody>
            <c:forEach var="r" items="${recursos}">
                <tr>
                    <td><span class="producto-codigo"><c:out value="${r.codigo}" /></span></td>
                    <td class="fw-semibold"><c:out value="${r.nombre}" /></td>
                    <td><c:out value="${r.categoria}" /></td>
                    <td class="text-muted small"><c:out value="${r.descripcion}" /></td>
                    <td class="text-center fw-bold"><c:out value="${r.stock}" /></td>
                    <td class="text-center">
                        <span class="badge-stock ${r.agotado ? 'badge-stock--agotado' : 'badge-stock--normal'}">
                            ${r.agotado ? 'Sin unidades' : 'Disponible'}
                        </span>
                    </td>
                    <td class="text-end">
                        <button type="button" class="btn btn-accion btn-accion-primary btn-editar-equipo"
                                data-bs-toggle="modal" data-bs-target="#modalEquipo" title="Editar equipo"
                                data-id="${r.id}"
                                data-codigo="${fn:escapeXml(r.codigo)}"
                                data-nombre="${fn:escapeXml(r.nombre)}"
                                data-categoria="${fn:escapeXml(r.categoria)}"
                                data-descripcion="${fn:escapeXml(r.descripcion)}"
                                data-stock="${r.stock}">
                            <i class="fa-solid fa-pen-to-square"></i>
                        </button>
                        <form method="post" action="${ctx}/equipos" class="d-inline"
                              data-confirmar="¿Dar de baja el equipo ${fn:escapeXml(r.nombre)}?"
                              data-confirmar-tipo="peligro">
                            <input type="hidden" name="_csrf" value="${sessionScope.csrf}">
                            <input type="hidden" name="accion" value="eliminar">
                            <input type="hidden" name="id" value="${r.id}">
                            <button type="submit" class="btn btn-accion btn-accion-danger" title="Dar de baja">
                                <i class="fa-solid fa-trash"></i>
                            </button>
                        </form>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty recursos}">
                <tr>
                    <td colspan="7">
                        <div class="empty-state">
                            <i class="fa-solid fa-laptop"></i>
                            <span class="empty-state-titulo">No hay equipos</span>
                            <span class="empty-state-texto">Registra el primero con el botón "Nuevo equipo".</span>
                        </div>
                    </td>
                </tr>
            </c:if>
            </tbody>
        </table>
    </div>
</div>

<div class="modal fade" id="modalEquipo" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <form method="post" action="${ctx}/equipos" autocomplete="off" data-cargando novalidate>
                <div class="modal-header">
                    <h5 class="modal-title" id="modalEquipoTitulo">${recurso.nuevo ? 'Nuevo equipo' : 'Editar equipo'}</h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body">
                    <input type="hidden" name="_csrf" value="${sessionScope.csrf}">
                    <input type="hidden" name="accion" value="guardar">
                    <input type="hidden" name="id" value="${recurso.id}">

                    <div class="row g-3">
                        <div class="col-12 col-md-5">
                            <label class="form-label" for="codigo">Código</label>
                            <input type="text" class="form-control" id="codigo" name="codigo" maxlength="50"
                                   value="${fn:escapeXml(recurso.codigo)}" required>
                        </div>
                        <div class="col-12 col-md-7">
                            <label class="form-label" for="nombre">Nombre</label>
                            <input type="text" class="form-control" id="nombre" name="nombre" maxlength="150"
                                   value="${fn:escapeXml(recurso.nombre)}" required>
                        </div>
                        <div class="col-12 col-md-7">
                            <label class="form-label" for="categoria">Categoría</label>
                            <input type="text" class="form-control" id="categoria" name="categoria" maxlength="100"
                                   placeholder="Ej: Cómputo, Multimedia..."
                                   value="${fn:escapeXml(recurso.categoria)}" required>
                        </div>
                        <div class="col-12 col-md-5">
                            <label class="form-label" for="stock">Cantidad</label>
                            <input type="number" class="form-control" id="stock" name="stock" min="0"
                                   value="${recurso.stock}" required>
                        </div>
                        <div class="col-12">
                            <label class="form-label" for="descripcion">Descripción</label>
                            <textarea class="form-control" id="descripcion" name="descripcion" rows="2"
                                      maxlength="500"><c:out value="${recurso.descripcion}" /></textarea>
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
    <span class="d-none" data-modal-autoabrir="modalEquipo"></span>
</c:if>

<script>
    (function () {
        var tituloEl = document.getElementById("modalEquipoTitulo");
        document.getElementById("btnNuevoEquipo").addEventListener("click", function () {
            tituloEl.textContent = "Nuevo equipo";
        });
        document.querySelectorAll(".btn-editar-equipo").forEach(function (boton) {
            boton.addEventListener("click", function () {
                tituloEl.textContent = "Editar equipo";
            });
        });
    })();
</script>

<c:if test="${not empty recursos}">
    <script>
        function inicializarTablaEquipos() {
            if ($.fn.DataTable.isDataTable("#tablaEquipos")) {
                return;
            }
            $("#tablaEquipos").DataTable({
                language: DATATABLES_ES,
                pageLength: 10,
                responsive: true,
                autoWidth: false,
                columnDefs: [{ orderable: false, targets: [6] }]
            });
        }
        if (document.readyState === "loading") {
            document.addEventListener("DOMContentLoaded", inicializarTablaEquipos);
        } else {
            inicializarTablaEquipos();
        }
    </script>
</c:if>

<%@ include file="/WEB-INF/views/layout/scripts.jspf" %>
