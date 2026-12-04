<%@ include file="/WEB-INF/views/layout/head.jspf" %>
<c:set var="activo" value="asistencias" />
<%@ include file="/WEB-INF/views/layout/menu.jspf" %>

<div class="page-header d-flex justify-content-between align-items-center mb-4">
    <div>
        <h3 class="page-title mb-1 fw-bold text-dark">Control de Asistencias</h3>
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0">
                <li class="breadcrumb-item"><a href="${ctx}/dashboard">Inicio</a></li>
                <li class="breadcrumb-item active" aria-current="page">Asistencias</li>
            </ol>
        </nav>
    </div>
    <div>
        <a href="${ctx}/asistencia" class="btn btn-primary d-flex align-items-center gap-2" style="background-color: #6f42c1; border-color: #6f42c1;">
            <i class="fa-solid fa-id-card"></i> Marcar Ingreso / Salida
        </a>
    </div>
</div>

<div class="card border-0 shadow-sm rounded-4">
    <div class="card-body p-4 text-center py-5">
        <div class="rounded-circle d-inline-flex p-4 mb-3" style="background-color: #f3e8ff; color: #6f42c1;">
            <i class="fa-solid fa-clipboard-user fs-1"></i>
        </div>
        <h4 class="fw-bold mb-2">Historial y Registro de Asistencias</h4>
        <p class="text-muted mx-auto mb-4" style="max-width: 480px;">
            Consulta el registro en tiempo real de ingresos y salidas del personal docente, administrativo y estudiantes del instituto.
        </p>
        <div class="d-flex justify-content-center gap-2">
            <a href="${ctx}/personas" class="btn btn-outline-secondary rounded-3 px-4">
                <i class="fa-solid fa-users me-1"></i> Consultar Personas
            </a>
            <a href="${ctx}/reportes" class="btn btn-outline-primary rounded-3 px-4" style="color: #6f42c1; border-color: #6f42c1;">
                <i class="fa-solid fa-file-pdf me-1"></i> Generar Reportes PDF
            </a>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/views/layout/scripts.jspf" %>