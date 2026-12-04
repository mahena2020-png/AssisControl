<%@ include file="/WEB-INF/views/layout/head.jspf" %>
<c:set var="activo" value="dashboard" />
<%@ include file="/WEB-INF/views/layout/menu.jspf" %>

<div class="page-header dashboard-header">
    <div>
        <span class="dashboard-eyebrow">ASSISCONTROL · IESTP A.A.C.D.</span>
        <h1 class="page-title">Panel de control</h1>
        <p class="page-subtitle">Controla la entrada de estudiantes: confirma su matrícula vigente en el padrón antes de registrar la asistencia.</p>
    </div>
    <a class="btn btn-primary dashboard-primary-action" href="${ctx}/accesos-detalle?accion=nuevo">
        <i class="fa-solid fa-shield-halved me-2"></i>Verificar ingreso
    </a>
</div>

<section class="dashboard-kpis" aria-label="Resumen del instituto">
    <article class="dashboard-kpi dashboard-kpi--blue">
        <div class="dashboard-kpi-icon"><i class="fa-solid fa-user-graduate"></i></div>
        <div><span>Matriculados vigentes</span><strong><c:out value="${matriculadosVigentes}"/></strong><small>Habilitados para validar ingreso</small></div>
        <c:if test="${sessionScope.usuario.administrador}"><a href="${ctx}/estudiantes" aria-label="Ver estudiantes"><i class="fa-solid fa-arrow-up-right-from-square"></i></a></c:if>
    </article>
    <article class="dashboard-kpi dashboard-kpi--green">
        <div class="dashboard-kpi-icon"><i class="fa-solid fa-user-slash"></i></div>
        <div><span>No matriculados</span><strong><c:out value="${noMatriculados}"/></strong><small>Ingreso no habilitado</small></div>
        <a href="${ctx}/accesos-detalle" aria-label="Ver asistencias"><i class="fa-solid fa-arrow-up-right-from-square"></i></a>
    </article>
    <c:if test="${sessionScope.usuario.administrador}"><article class="dashboard-kpi dashboard-kpi--amber">
        <div class="dashboard-kpi-icon"><i class="fa-solid fa-hourglass-half"></i></div>
        <div><span>Matrículas por verificar</span><strong><c:out value="${matriculasPendientes}"/></strong><small>Administración debe revisar el padrón</small></div>
        <a href="${ctx}/estudiantes" aria-label="Revisar matrículas"><i class="fa-solid fa-arrow-up-right-from-square"></i></a>
    </article></c:if>
    <article class="dashboard-kpi dashboard-kpi--violet">
        <div class="dashboard-kpi-icon"><i class="fa-solid fa-arrow-right-to-bracket"></i></div>
        <div><span>Ingresos de hoy</span><strong><c:out value="${resumen.totalIngresos}"/></strong><small>Marcaciones del instituto</small></div>
        <a href="${ctx}/accesos-detalle" aria-label="Ver ingresos"><i class="fa-solid fa-arrow-up-right-from-square"></i></a>
    </article>
</section>

<section class="dashboard-content-grid">
    <article class="dashboard-panel dashboard-activity">
        <div class="dashboard-panel-heading">
            <div><span class="dashboard-eyebrow">CONTROL DE INGRESO</span><h2>Asistencia reciente</h2><p>Últimas entradas y salidas de estudiantes registradas por el personal.</p></div>
            <a class="btn btn-light btn-sm" href="${ctx}/accesos-detalle">Ver asistencias <i class="fa-solid fa-arrow-right ms-1"></i></a>
        </div>
        <c:choose>
            <c:when test="${not empty accesosRecientes}">
                <div class="dashboard-activity-list">
                    <c:forEach var="acceso" items="${accesosRecientes}">
                        <div class="dashboard-activity-row">
                            <span class="dashboard-activity-icon ${acceso.tipoAcceso == 'INGRESO' ? 'is-entry' : 'is-exit'}"><i class="fa-solid ${acceso.tipoAcceso == 'INGRESO' ? 'fa-arrow-right-to-bracket' : 'fa-arrow-right-from-bracket'}"></i></span>
                            <div class="dashboard-activity-main"><strong><c:out value="${acceso.estudianteNombre}"/></strong><span><c:out value="${acceso.estudianteCodigo}"/> · <c:out value="${acceso.tipoAcceso}"/></span></div>
                            <div class="dashboard-activity-meta"><span class="dashboard-status"><c:out value="${acceso.estado}"/></span><time><c:out value="${acceso.fechaRegistro}"/></time></div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div class="dashboard-empty"><span><i class="fa-regular fa-clipboard"></i></span><strong>Aún no hay movimientos registrados</strong><p>Cuando se registre un ingreso o salida, aparecerá aquí para facilitar el seguimiento.</p><a href="${ctx}/accesos-detalle?accion=nuevo" class="btn btn-outline-primary btn-sm">Registrar el primero</a></div>
            </c:otherwise>
        </c:choose>
    </article>

    <aside class="dashboard-side-stack">
        <article class="dashboard-panel dashboard-today">
            <span class="dashboard-eyebrow">HOY</span><h2>Asistencia del día</h2>
            <div class="dashboard-today-total"><strong><c:out value="${resumen.totalAccesos}"/></strong><span>movimientos completados</span></div>
            <div class="dashboard-progress"><span style="width: ${resumen.totalAccesos == 0 ? 0 : (resumen.totalIngresos * 100 / resumen.totalAccesos)}%"></span></div>
            <div class="dashboard-today-legend"><span><i class="dot-entry"></i>Ingresos <b><c:out value="${resumen.totalIngresos}"/></b></span><span><i class="dot-exit"></i>Salidas <b><c:out value="${resumen.totalSalidas}"/></b></span></div>
        </article>
    </aside>
</section>

<section class="dashboard-modules" aria-labelledby="tituloModulos">
    <div class="dashboard-modules-heading">
        <div><span class="dashboard-eyebrow">ÁREAS DE TRABAJO</span><h2 id="tituloModulos">Módulos del sistema</h2><p>Entra a una sección para ver y administrar su propia información.</p></div>
    </div>
    <div class="dashboard-modules-grid">
        <a class="dashboard-module-card" href="${ctx}/accesos-detalle">
            <span class="dashboard-module-icon is-blue"><i class="fa-solid fa-clipboard-user"></i></span>
            <span class="dashboard-module-copy"><strong>Asistencias</strong><small>Ingresos, salidas e historial de movimientos.</small><em><c:out value="${resumen.totalAccesos}"/> movimientos hoy</em></span>
            <i class="fa-solid fa-arrow-up-right-from-square dashboard-module-arrow"></i>
        </a>
        <c:if test="${sessionScope.usuario.administrador}"><a class="dashboard-module-card" href="${ctx}/estudiantes">
            <span class="dashboard-module-icon is-green"><i class="fa-solid fa-user-graduate"></i></span>
            <span class="dashboard-module-copy"><strong>Padrón y matrícula</strong><small>Consulta fichas y confirma su estado de matrícula.</small><em><c:out value="${matriculadosVigentes}"/> matriculados · <c:out value="${matriculasPendientes}"/> pendientes</em></span>
            <i class="fa-solid fa-arrow-up-right-from-square dashboard-module-arrow"></i>
        </a></c:if>
        <a class="dashboard-module-card" href="${ctx}/personas">
            <span class="dashboard-module-icon is-amber"><i class="fa-solid fa-address-card"></i></span>
            <span class="dashboard-module-copy"><strong>${sessionScope.usuario.nombreRol eq 'Vigilante' ? 'Visitantes' : 'Personas externas'}</strong><small>Consulta y registro de personas ajenas al padrón estudiantil. No valida matrícula.</small><em>Revisión de identidad en puerta</em></span>
            <i class="fa-solid fa-arrow-up-right-from-square dashboard-module-arrow"></i>
        </a>
        <c:if test="${sessionScope.usuario.administrador}"><a class="dashboard-module-card" href="${ctx}/equipos">
            <span class="dashboard-module-icon is-violet"><i class="fa-solid fa-laptop"></i></span>
            <span class="dashboard-module-copy"><strong>Equipos y recursos</strong><small>Inventario, existencias y disponibilidad.</small><em><c:out value="${resumenRecursos.stockTotal}"/> unidades disponibles</em></span>
            <i class="fa-solid fa-arrow-up-right-from-square dashboard-module-arrow"></i>
        </a></c:if>
        <c:if test="${sessionScope.usuario.administrador}">
            <a class="dashboard-module-card" href="${ctx}/usuarios">
                <span class="dashboard-module-icon is-blue"><i class="fa-solid fa-user-shield"></i></span>
                <span class="dashboard-module-copy"><strong>Usuarios</strong><small>Cuentas, roles y permisos de acceso.</small><em><c:out value="${totalUsuarios}"/> cuentas activas</em></span>
                <i class="fa-solid fa-arrow-up-right-from-square dashboard-module-arrow"></i>
            </a>
        </c:if>
        <a class="dashboard-module-card" href="${ctx}/perfil">
            <span class="dashboard-module-icon is-slate"><i class="fa-solid fa-circle-user"></i></span>
            <span class="dashboard-module-copy"><strong>Mi perfil</strong><small>Datos personales y seguridad de la cuenta.</small><em>Preferencias de usuario</em></span>
            <i class="fa-solid fa-arrow-up-right-from-square dashboard-module-arrow"></i>
        </a>
    </div>
</section>

<c:if test="${sessionScope.usuario.administrador and resumenRecursos.agotados gt 0}">
    <div class="dashboard-stock-alert"><i class="fa-solid fa-triangle-exclamation"></i><span><strong>Atención al inventario:</strong> <c:out value="${resumenRecursos.agotados}"/> recurso(s) activo(s) tienen existencias agotadas.</span><a href="${ctx}/equipos">Revisar equipos <i class="fa-solid fa-arrow-right"></i></a></div>
</c:if>

<%@ include file="/WEB-INF/views/layout/scripts.jspf" %>
