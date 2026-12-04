<%@ include file="/WEB-INF/views/layout/head.jspf" %>
<c:set var="activo" value="asistencia" />
<%@ include file="/WEB-INF/views/layout/menu.jspf" %>

<div class="page-header d-flex justify-content-between align-items-center mb-4">
    <div>
        <h3 class="page-title mb-1 fw-bold text-dark">Control de Accesos y Asistencias</h3>
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0">
                <li class="breadcrumb-item"><a href="${ctx}/dashboard">Inicio</a></li>
                <li class="breadcrumb-item active" aria-current="page">Control de Asistencia</li>
            </ol>
        </nav>
    </div>
    <div>
        <a href="${ctx}/asistencia?action=nuevo" class="btn btn-primary d-flex align-items-center gap-2" style="background-color: #4f46e5; border-color: #4f46e5;">
            <i class="fa-solid fa-id-card"></i> Registrar Acceso DNI
        </a>
    </div>
</div>

<div class="row g-3">
    <!-- Card Estudiantes -->
    <div class="col-md-4">
        <div class="card border-0 shadow-sm rounded-4 h-100 p-4">
            <div class="d-flex align-items-center gap-3 mb-3">
                <span class="rounded-3 p-3 text-white" style="background-color: #4f46e5;">
                    <i class="fa-solid fa-user-graduate fs-4"></i>
                </span>
                <div>
                    <h5 class="fw-bold mb-0">Estudiantes</h5>
                    <span class="text-muted small">Control de Asistencia Activo</span>
                </div>
            </div>
            <p class="text-muted small mb-0">Registro e historial de ingresos y salidas del alumnado institucional.</p>
        </div>
    </div>

    <!-- Card Docentes y Personal -->
    <div class="col-md-4">
        <div class="card border-0 shadow-sm rounded-4 h-100 p-4">
            <div class="d-flex align-items-center gap-3 mb-3">
                <span class="rounded-3 p-3 text-white" style="background-color: #059669;">
                    <i class="fa-solid fa-chalkboard-user fs-4"></i>
                </span>
                <div>
                    <h5 class="fw-bold mb-0">Docentes y Personal</h5>
                    <span class="text-muted small">Marca de Jornada Laboral</span>
                </div>
            </div>
            <p class="text-muted small mb-0">Monitoreo de entradas y salidas del plana docente y administrativo.</p>
        </div>
    </div>

    <!-- Card Visitantes / Terceros -->
    <div class="col-md-4">
        <div class="card border-0 shadow-sm rounded-4 h-100 p-4">
            <div class="d-flex align-items-center gap-3 mb-3">
                <span class="rounded-3 p-3 text-white" style="background-color: #2563eb;">
                    <i class="fa-solid fa-person-walking-arrow-right fs-4"></i>
                </span>
                <div>
                    <h5 class="fw-bold mb-0">Visitantes</h5>
                    <span class="text-muted small">Control de Entradas / DNI</span>
                </div>
            </div>
            <p class="text-muted small mb-0">Registro temporal de personas externas e invitadas a la institución.</p>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/views/layout/scripts.jspf" %>