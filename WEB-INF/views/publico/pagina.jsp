<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <c:choose>
        <c:when test="${pagina eq 'inicio'}"><title>AssisControl | Gestión institucional</title></c:when>
        <c:when test="${pagina eq 'nosotros'}"><title>Sobre AssisControl</title></c:when>
        <c:when test="${pagina eq 'programas'}"><title>Programas | AssisControl</title></c:when>
        <c:when test="${pagina eq 'manual'}"><title>Guía de uso | AssisControl</title></c:when>
        <c:when test="${pagina eq 'justificacion'}"><title>Formato de justificación | AssisControl</title></c:when>
        <c:otherwise><title>Contacto | AssisControl</title></c:otherwise>
    </c:choose>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/libs/fontawesome/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/fonts.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/portal.css">
</head>
<body class="portal-body">
<nav class="navbar navbar-expand-lg fixed-top portal-nav">
    <div class="container portal-container">
        <a class="navbar-brand portal-brand d-flex align-items-center" href="${pageContext.request.contextPath}/pagina/inicio">
            <img src="${pageContext.request.contextPath}/assets/images/users/LOGO1.png" alt="Logo institucional">
            <span class="d-flex flex-column"><strong>AssisControl</strong><small>Control de ingreso y asistencia</small></span>
        </a>
        <button class="navbar-toggler portal-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#portalMenu" aria-controls="portalMenu" aria-expanded="false" aria-label="Abrir menú"><i class="fa-solid fa-bars"></i></button>
        <div class="collapse navbar-collapse" id="portalMenu">
            <ul class="navbar-nav mx-auto">
                <li class="nav-item"><a class="nav-link ${pagina eq 'inicio' ? 'active' : ''}" href="${pageContext.request.contextPath}/pagina/inicio">Inicio</a></li>
                <li class="nav-item"><a class="nav-link ${pagina eq 'nosotros' ? 'active' : ''}" href="${pageContext.request.contextPath}/pagina/nosotros">Nosotros</a></li>
                <li class="nav-item"><a class="nav-link ${pagina eq 'programas' ? 'active' : ''}" href="${pageContext.request.contextPath}/pagina/programas">Programas</a></li>
                <li class="nav-item"><a class="nav-link ${pagina eq 'contacto' ? 'active' : ''}" href="${pageContext.request.contextPath}/pagina/contacto">Contacto</a></li>
            </ul>
            <a class="portal-login-link" href="${pageContext.request.contextPath}/login"><i class="fa-solid fa-arrow-right-to-bracket"></i> Personal</a>
        </div>
    </div>
</nav>

<main class="portal-main"><div class="container portal-container">
    <c:choose>
        <c:when test="${pagina eq 'inicio'}">
            <section class="portal-home-hero">
                <div class="portal-home-copy">
                    <span class="portal-eyebrow">Control de ingreso · IESTP AACD</span>
                    <h1>Ingreso verificado para <span>estudiantes matriculados.</span></h1>
                    <p class="portal-lead">El personal autorizado consulta el estado de matrícula en el padrón, compara el carné con la persona presente y registra la asistencia. Si la matrícula no está vigente o falta verificarla, no se registra el ingreso.</p>
                    <div class="portal-actions"><a class="portal-btn-primary" href="${pageContext.request.contextPath}/informacion/asistencias">Ver cómo se valida el ingreso <i class="fa-solid fa-arrow-right"></i></a><a class="portal-btn-quiet" href="#como-funciona">Protocolo</a></div>
                    <div class="portal-proof"><span><i class="fa-solid fa-circle-check"></i> Matrícula vigente</span><span><i class="fa-solid fa-shield-halved"></i> DNI y carné institucional</span></div>
                </div>
                <figure class="portal-hero-photo">
                    <img src="${pageContext.request.contextPath}/assets/images/publico/aula-estudiantes.png" alt="Estudiantes del IESTP aprendiendo programación y tecnología en el aula" fetchpriority="high">
                    <figcaption><span class="portal-hero-photo-icon"><i class="fa-solid fa-clipboard-check"></i></span><span><strong>Verificación antes de registrar el ingreso</strong><small>Matrícula vigente · identidad confirmada</small></span></figcaption>
                </figure>
            </section>
            <section id="como-funciona" class="home-benefits" aria-label="Funciones del control de ingreso y asistencia">
                <article class="benefit-tile"><span class="benefit-icon"><i class="fa-solid fa-id-card"></i></span><div><strong>Verifica la matrícula</strong><p>El personal distingue fichas matriculadas, no matriculadas y pendientes de revisión.</p></div></article>
                <article class="benefit-tile"><span class="benefit-icon"><i class="fa-solid fa-user-check"></i></span><div><strong>Confirma la identidad</strong><p>El personal comprueba el DNI y el carné institucional de la persona.</p></div></article>
                <article class="benefit-tile"><span class="benefit-icon"><i class="fa-solid fa-ban"></i></span><div><strong>Detén ingresos no validados</strong><p>Si no hay matrícula vigente o la identidad no coincide, no se registra el ingreso.</p></div></article>
            </section>
            <section class="portal-section portal-services" aria-label="Portal del alumno">
                <div class="portal-section-title"><div><span class="portal-eyebrow">Consulta complementaria</span><h2>La cuenta del alumno no es un pase de ingreso.</h2><p>Sirve para revisar las propias marcaciones. La autorización para entrar se comprueba presencialmente contra la matrícula vigente y el carné institucional.</p></div></div>
                <div class="row g-3">
                    <div class="col-lg-7"><article class="portal-card portal-service-card"><span class="portal-icon"><i class="fa-solid fa-user-graduate"></i></span><h3>Consulta de marcaciones</h3><p>El alumno con cuenta validada puede revisar sus entradas y salidas. Esta cuenta no autoriza el ingreso al instituto.</p><div class="portal-actions"><a class="portal-btn-primary" href="${pageContext.request.contextPath}/pagina/programas#programas-estudio">Ver programas <i class="fa-solid fa-arrow-right"></i></a><a class="portal-btn-quiet" href="${pageContext.request.contextPath}/pagina/programas#consultar-asistencia">Ya tengo cuenta</a></div></article></div>
                    <div class="col-lg-5"><article class="portal-card portal-service-card"><span class="portal-icon"><i class="fa-solid fa-id-card-clip"></i></span><h3>¿Tu matrícula no figura vigente?</h3><p>Administración debe contrastar tu ficha con el padrón académico antes de habilitar el ingreso.</p><a class="portal-card-link" href="${pageContext.request.contextPath}/pagina/contacto#matricula">Cómo pedir una revisión <i class="fa-solid fa-arrow-right"></i></a></article></div>
                </div>
            </section>
        </c:when>
        <c:when test="${pagina eq 'nosotros'}">
            <section class="portal-page-heading"><div><span class="portal-eyebrow">Quiénes somos</span><h1>Asistencia de entrada y padrón de matrícula.</h1><p>AssisControl ayuda al personal del instituto a distinguir quién está matriculado, quién no y qué fichas aún requieren revisión. Para registrar la entrada, se comprueba la matrícula vigente y se verifica el carné de la persona presente.</p></div></section>
            <div class="row g-3"><div class="col-lg-7"><section class="portal-card h-100"><span class="portal-eyebrow">Protocolo de ingreso</span><h2 style="font-size:1.28rem">Tres comprobaciones antes de registrar una entrada</h2><p>La validación del sistema apoya la decisión del personal autorizado. No reemplaza la verificación presencial ni una barrera física.</p><div class="row g-3 mt-3"><div class="col-sm-6"><div class="portal-step"><span class="portal-step-num">01</span><p>Busca el DNI exacto y revisa el estado de matrícula en el padrón.</p></div></div><div class="col-sm-6"><div class="portal-step"><span class="portal-step-num">02</span><p>Comprueba que la foto del carné corresponda a la persona presente.</p></div></div><div class="col-sm-6"><div class="portal-step"><span class="portal-step-num">03</span><p>Registra la asistencia solo con matrícula vigente y carné coincidente.</p></div></div><div class="col-sm-6"><div class="portal-step"><span class="portal-step-num">04</span><p>Si no está matriculado, está pendiente o no coincide, no registres el ingreso y deriva el caso a Administración.</p></div></div></div></section></div>
                <div class="col-lg-5"><section class="portal-card h-100" style="background:linear-gradient(145deg,#15384c,#1c5e87);border:0;color:#fff"><span class="portal-eyebrow" style="color:#9dd4ff">Para la comunidad educativa</span><h2 style="color:#fff;font-size:1.35rem">Cada persona ve lo que necesita.</h2><p style="color:rgba(255,255,255,.85)">Alumnos: consulta personal de marcaciones. Personal: gestión institucional según el rol asignado. Las solicitudes de justificación siguen el procedimiento vigente del instituto.</p><div class="d-flex flex-wrap gap-2 mt-4"><span class="demo-pill">Estudiantes</span><span class="demo-pill">Asistencia</span><span class="demo-pill">Programas</span><span class="demo-pill">Soporte</span></div></section></div></div>
            <section class="portal-section"><div class="portal-section-title"><div><span class="portal-eyebrow">Funciones conectadas</span><h2>La plataforma acompaña el flujo institucional</h2></div></div><div class="row g-3"><div class="col-md-6 col-lg-3"><article class="portal-card"><span class="portal-icon"><i class="fa-solid fa-clipboard-check"></i></span><h3>Seguimiento</h3><p>Registros de asistencia para revisar ingresos, salidas y movimientos.</p></article></div><div class="col-md-6 col-lg-3"><article class="portal-card"><span class="portal-icon"><i class="fa-solid fa-address-book"></i></span><h3>Información académica</h3><p>Padrón de estudiantes organizado por programa, semestre y turno.</p></article></div><div class="col-md-6 col-lg-3"><article class="portal-card"><span class="portal-icon"><i class="fa-solid fa-boxes-stacked"></i></span><h3>Control de recursos</h3><p>Consulta de equipos, disponibilidad y ubicación institucional.</p></article></div><div class="col-md-6 col-lg-3"><article class="portal-card"><span class="portal-icon"><i class="fa-solid fa-shield-halved"></i></span><h3>Acceso definido</h3><p>Usuarios y permisos para mantener cada función en su contexto.</p></article></div></div></section>
        </c:when>
        <c:when test="${pagina eq 'modulos'}">
            <section class="portal-page-heading"><div><span class="portal-eyebrow">Herramientas internas</span><h1>El personal organiza el trabajo desde aquí.</h1><p>Estos módulos son para docentes y personal autorizado. El alumno consulta sus propias marcaciones desde el Portal del alumno.</p></div><a class="portal-btn-quiet" href="${pageContext.request.contextPath}/pagina/programas#consultar-asistencia">Portal del alumno <i class="fa-solid fa-arrow-right"></i></a></section>
            <div class="portal-callout"><div><strong>Módulos de gestión institucional</strong><span>Panel de control, asistencias, estudiantes, visitantes, equipos, usuarios y reportes están disponibles según el rol del personal.</span></div><i class="portal-callout-icon fa-solid fa-diagram-project"></i></div>
            <div class="row g-3">
                <div class="col-md-6 col-lg-4"><article class="portal-card portal-module-card"><span class="portal-icon"><i class="fa-solid fa-chart-line"></i></span><h2>Panel de control</h2><p>Resumen de estudiantes matriculados, pendientes de validar y asistencias de entrada.</p><span class="portal-module-meta"><i class="fa-solid fa-circle-check"></i> Seguimiento del ingreso</span><a class="portal-card-link" href="${pageContext.request.contextPath}/informacion/panel">Conocer el módulo <i class="fa-solid fa-arrow-right"></i></a></article></div>
                <div class="col-md-6 col-lg-4"><article class="portal-card portal-module-card"><span class="portal-icon"><i class="fa-solid fa-clipboard-user"></i></span><h2>Control de ingreso</h2><p>Comprueba matrícula vigente y compara el carné antes de registrar la entrada del estudiante.</p><span class="portal-module-meta"><i class="fa-solid fa-circle-check"></i> Verificación por personal autorizado</span><a class="portal-card-link" href="${pageContext.request.contextPath}/informacion/asistencias">Conocer el módulo <i class="fa-solid fa-arrow-right"></i></a></article></div>
                <div class="col-md-6 col-lg-4"><article class="portal-card portal-module-card"><span class="portal-icon"><i class="fa-solid fa-user-graduate"></i></span><h2>Padrón y matrícula</h2><p>Consulta fichas y distingue estudiantes matriculados, no matriculados y pendientes de verificación.</p><span class="portal-module-meta"><i class="fa-solid fa-circle-check"></i> Estado revisado por Administración</span><a class="portal-card-link" href="${pageContext.request.contextPath}/informacion/estudiantes">Conocer el módulo <i class="fa-solid fa-arrow-right"></i></a></article></div>
                <div class="col-md-6 col-lg-4"><article class="portal-card portal-module-card"><span class="portal-icon"><i class="fa-solid fa-address-card"></i></span><h2>Directorio de personas externas</h2><p>Consulta datos básicos para gestión administrativa. Estar en el directorio no autoriza el ingreso.</p><span class="portal-module-meta"><i class="fa-solid fa-circle-check"></i> Sin permiso automático de entrada</span><a class="portal-card-link" href="${pageContext.request.contextPath}/informacion/visitantes">Conocer el módulo <i class="fa-solid fa-arrow-right"></i></a></article></div>
                <div class="col-md-6 col-lg-4"><article class="portal-card portal-module-card"><span class="portal-icon"><i class="fa-solid fa-laptop"></i></span><h2>Equipos y recursos</h2><p>Inventario, disponibilidad, estado y ubicación de los equipos.</p><span class="portal-module-meta"><i class="fa-solid fa-circle-check"></i> Recursos institucionales</span><a class="portal-card-link" href="${pageContext.request.contextPath}/informacion/equipos">Conocer el módulo <i class="fa-solid fa-arrow-right"></i></a></article></div>
                <div class="col-md-6 col-lg-4"><article class="portal-card portal-module-card"><span class="portal-icon"><i class="fa-solid fa-user-shield"></i></span><h2>Usuarios y roles</h2><p>Administración de cuentas y permisos para el personal autorizado.</p><span class="portal-module-meta"><i class="fa-solid fa-circle-check"></i> Acceso por función</span><a class="portal-card-link" href="${pageContext.request.contextPath}/informacion/usuarios">Conocer el módulo <i class="fa-solid fa-arrow-right"></i></a></article></div>
            </div>
        </c:when>
        <c:when test="${pagina eq 'programas'}">
            <section class="portal-page-heading"><div><span class="portal-eyebrow">Información académica</span><h1>Consulta tu programa y tus marcaciones.</h1><p>Este espacio sirve para solicitar una cuenta de consulta. No es un pase de entrada: el ingreso se valida presencialmente con la matrícula vigente y el carné institucional.</p></div></section>
            <div class="portal-callout"><div><strong>Crear cuenta no autoriza el ingreso</strong><span>La cuenta permite consultar las propias marcaciones. En la puerta, el personal verifica la matrícula vigente y el carné institucional.</span></div><i class="portal-callout-icon fa-solid fa-shield-halved"></i></div>
            <div id="consultar-asistencia" class="portal-callout"><div><strong>¿Ya tienes una cuenta de alumno?</strong><span>Inicia sesión y tus asistencias aparecerán aquí mismo, sin abrir el sistema del personal.</span></div><button class="portal-btn-quiet student-inline-open" type="button" data-mode="login">Ver mis asistencias <i class="fa-solid fa-arrow-right"></i></button></div>
            <section id="portal-estudiante-inline" class="student-inline-portal" hidden aria-live="polite">
                <div class="student-inline-heading"><div><span class="portal-eyebrow">Portal privado del alumno</span><h2 id="student-inline-title">Crea tu espacio estudiantil</h2><p id="student-inline-description">Elige tu programa y usa el DNI que figura en tu ficha académica.</p></div><button type="button" class="student-inline-close" aria-label="Cerrar">Cerrar</button></div>
                <div class="student-inline-modes"><button type="button" data-inline-mode="register" class="is-active">Crear cuenta</button><button type="button" data-inline-mode="login">Ya tengo cuenta</button></div>
                <div id="student-inline-message" class="student-inline-message" role="status" hidden></div>
                <div id="student-inline-register">
                    <form id="student-register-form" action="${pageContext.request.contextPath}/registro-estudiante" method="post" class="student-inline-form" autocomplete="off">
                        <input type="hidden" name="_csrf" value="${sessionScope.csrf}"><input type="hidden" name="programa">
                        <label>Programa de estudios<select class="form-select" id="student-register-program" required><option value="">Selecciona tu programa</option><option>Asistencia Administrativa</option><option>Diseño y Programación Web</option><option>Electricidad Industrial</option><option>Electrónica Industrial</option><option>Mantenimiento de Maquinaria Pesada</option><option>Mecatrónica Automotriz</option><option>Mecánica de Producción Industrial</option><option>Metalurgia</option><option>Tecnología de Análisis Químico</option></select></label>
                        <label>DNI del estudiante<input name="dni" inputmode="numeric" pattern="[0-9]{8}" maxlength="8" placeholder="8 dígitos" autocomplete="off" data-autocompletar-dni data-url="${pageContext.request.contextPath}/consulta-dni" data-estado-objetivo="#estadoDniCuenta" data-vista-objetivo="#vistaDniCuenta" required><small id="estadoDniCuenta" data-estado-dni class="form-text" aria-live="polite">Al completar el DNI, confirmaremos el nombre registrado.</small><small id="vistaDniCuenta" data-vista-dni class="form-text fw-semibold" aria-live="polite"></small></label>
                        <label>Crea una contraseña<input type="password" name="password" minlength="8" autocomplete="new-password" required></label>
                        <label>Confirma tu contraseña<input type="password" name="confirmacion" minlength="8" autocomplete="new-password" required></label>
                        <button class="portal-btn-primary" type="submit">Crear cuenta de alumno <i class="fa-solid fa-arrow-right"></i></button>
                    </form>
                    <p class="student-inline-footnote"><i class="fa-solid fa-shield-halved"></i> Esta cuenta sirve para consultar tus marcaciones después de la validación del instituto. No habilita ni sustituye la verificación presencial de ingreso.</p>
                </div>
                <div id="student-inline-login" hidden>
                    <form id="student-login-form" action="${pageContext.request.contextPath}/alumnos" method="post" class="student-inline-form" autocomplete="on">
                        <input type="hidden" name="_csrf" value="${sessionScope.csrf}"><input type="hidden" name="programa">
                        <label>Programa de estudios<select class="form-select" id="student-login-program" required><option value="">Selecciona tu programa</option><option>Asistencia Administrativa</option><option>Diseño y Programación Web</option><option>Electricidad Industrial</option><option>Electrónica Industrial</option><option>Mantenimiento de Maquinaria Pesada</option><option>Mecatrónica Automotriz</option><option>Mecánica de Producción Industrial</option><option>Metalurgia</option><option>Tecnología de Análisis Químico</option></select></label>
                        <label>DNI<input name="dni" inputmode="numeric" pattern="[0-9]{8}" maxlength="8" autocomplete="username" required></label>
                        <label>Contraseña<input type="password" name="password" autocomplete="current-password" required></label>
                        <button class="portal-btn-primary" type="submit">Mostrar mis asistencias <i class="fa-solid fa-arrow-right"></i></button>
                    </form>
                </div>
                <section id="student-inline-attendance" class="student-inline-attendance" hidden>
                    <header><div><span class="portal-eyebrow">Mis registros</span><h3 id="student-inline-name"></h3><p id="student-inline-profile"></p></div><form id="student-inline-logout" action="${pageContext.request.contextPath}/logout" method="post"><input type="hidden" name="_csrf" value="${sessionScope.csrf}"><button type="submit" class="portal-btn-quiet">Cerrar sesión</button></form></header>
                    <div class="student-inline-summary"><article><span>Marcaciones</span><strong id="student-inline-total">0</strong></article><article><span>Ingresos</span><strong id="student-inline-entries">0</strong></article><article><span>Salidas</span><strong id="student-inline-exits">0</strong></article></div>
                    <div class="student-inline-table-wrap"><table class="student-inline-table"><thead><tr><th>Fecha y hora</th><th>Movimiento</th><th>Estado</th></tr></thead><tbody id="student-inline-records"></tbody></table></div>
                    <p class="student-inline-footnote">Las marcaciones aparecen de más reciente a más antigua. AssisControl muestra ingresos y salidas registradas por el instituto.</p>
                </section>
            </section>
            <div id="programas-estudio" class="row g-3">
                <div class="col-sm-6 col-lg-4"><article class="portal-card portal-program-card"><span class="portal-program-kicker"><i class="fa-solid fa-book-open"></i> Catálogo académico</span><h2>Asistencia Administrativa</h2><p>Solicita una cuenta para consultar tus marcaciones. El ingreso se valida aparte.</p><button class="portal-card-link student-inline-open" type="button" data-mode="register" data-program="Asistencia Administrativa">Crear cuenta de consulta <i class="fa-solid fa-arrow-right"></i></button></article></div>
                <div class="col-sm-6 col-lg-4"><article class="portal-card portal-program-card"><span class="portal-program-kicker"><i class="fa-solid fa-book-open"></i> Catálogo académico</span><h2>Diseño y Programación Web</h2><p>Solicita una cuenta para consultar tus marcaciones. El ingreso se valida aparte.</p><button class="portal-card-link student-inline-open" type="button" data-mode="register" data-program="Diseño y Programación Web">Crear cuenta de consulta <i class="fa-solid fa-arrow-right"></i></button></article></div>
                <div class="col-sm-6 col-lg-4"><article class="portal-card portal-program-card"><span class="portal-program-kicker"><i class="fa-solid fa-book-open"></i> Catálogo académico</span><h2>Electricidad Industrial</h2><p>Solicita una cuenta para consultar tus marcaciones. El ingreso se valida aparte.</p><button class="portal-card-link student-inline-open" type="button" data-mode="register" data-program="Electricidad Industrial">Crear cuenta de consulta <i class="fa-solid fa-arrow-right"></i></button></article></div>
                <div class="col-sm-6 col-lg-4"><article class="portal-card portal-program-card"><span class="portal-program-kicker"><i class="fa-solid fa-book-open"></i> Catálogo académico</span><h2>Electrónica Industrial</h2><p>Solicita una cuenta para consultar tus marcaciones. El ingreso se valida aparte.</p><button class="portal-card-link student-inline-open" type="button" data-mode="register" data-program="Electrónica Industrial">Crear cuenta de consulta <i class="fa-solid fa-arrow-right"></i></button></article></div>
                <div class="col-sm-6 col-lg-4"><article class="portal-card portal-program-card"><span class="portal-program-kicker"><i class="fa-solid fa-book-open"></i> Catálogo académico</span><h2>Mantenimiento de Maquinaria Pesada</h2><p>Solicita una cuenta para consultar tus marcaciones. El ingreso se valida aparte.</p><button class="portal-card-link student-inline-open" type="button" data-mode="register" data-program="Mantenimiento de Maquinaria Pesada">Crear cuenta de consulta <i class="fa-solid fa-arrow-right"></i></button></article></div>
                <div class="col-sm-6 col-lg-4"><article class="portal-card portal-program-card"><span class="portal-program-kicker"><i class="fa-solid fa-book-open"></i> Catálogo académico</span><h2>Mecatrónica Automotriz</h2><p>Solicita una cuenta para consultar tus marcaciones. El ingreso se valida aparte.</p><button class="portal-card-link student-inline-open" type="button" data-mode="register" data-program="Mecatrónica Automotriz">Crear cuenta de consulta <i class="fa-solid fa-arrow-right"></i></button></article></div>
                <div class="col-sm-6 col-lg-4"><article class="portal-card portal-program-card"><span class="portal-program-kicker"><i class="fa-solid fa-book-open"></i> Catálogo académico</span><h2>Mecánica de Producción Industrial</h2><p>Solicita una cuenta para consultar tus marcaciones. El ingreso se valida aparte.</p><button class="portal-card-link student-inline-open" type="button" data-mode="register" data-program="Mecánica de Producción Industrial">Crear cuenta de consulta <i class="fa-solid fa-arrow-right"></i></button></article></div>
                <div class="col-sm-6 col-lg-4"><article class="portal-card portal-program-card"><span class="portal-program-kicker"><i class="fa-solid fa-book-open"></i> Catálogo académico</span><h2>Metalurgia</h2><p>Solicita una cuenta para consultar tus marcaciones. El ingreso se valida aparte.</p><button class="portal-card-link student-inline-open" type="button" data-mode="register" data-program="Metalurgia">Crear cuenta de consulta <i class="fa-solid fa-arrow-right"></i></button></article></div>
                <div class="col-sm-6 col-lg-4"><article class="portal-card portal-program-card"><span class="portal-program-kicker"><i class="fa-solid fa-book-open"></i> Catálogo académico</span><h2>Tecnología de Análisis Químico</h2><p>Solicita una cuenta para consultar tus marcaciones. El ingreso se valida aparte.</p><button class="portal-card-link student-inline-open" type="button" data-mode="register" data-program="Tecnología de Análisis Químico">Crear cuenta de consulta <i class="fa-solid fa-arrow-right"></i></button></article></div>
            </div>
        </c:when>
        <c:when test="${pagina eq 'manual'}">
            <section class="portal-page-heading"><div><span class="portal-eyebrow">Centro de ayuda</span><h1>Guía rápida de AssisControl.</h1><p>Instrucciones prácticas para las tareas habituales del sistema. El acceso a registros y marcaciones requiere una cuenta institucional autorizada.</p></div><button class="portal-btn-primary" type="button" onclick="window.print()"><i class="fa-solid fa-print"></i> Imprimir / guardar PDF</button></section>
            <div class="row g-3">
                <div class="col-lg-6"><article class="portal-card portal-guide-card"><span class="portal-step-num">01</span><h2>Registrar una asistencia</h2><ol><li>Ingresa a AssisControl con tu cuenta autorizada.</li><li>Abre <strong>Asistencias</strong> y elige el registro de acceso.</li><li>Busca a la persona por DNI en el terminal supervisado.</li><li>Confirma el tipo de movimiento y revisa el historial.</li></ol></article></div>
                <div class="col-lg-6"><article class="portal-card portal-guide-card"><span class="portal-step-num">02</span><h2>Consultar estudiantes</h2><ol><li>Abre <strong>Estudiantes</strong> desde el menú.</li><li>Busca por DNI, código o apellidos.</li><li>Verifica programa, semestre y turno antes de actualizar.</li><li>Los datos personales solo se muestran a usuarios autorizados.</li></ol></article></div>
                <div class="col-lg-6"><article class="portal-card portal-guide-card"><span class="portal-step-num">03</span><h2>Consultar personas externas o equipos</h2><ol><li>El padrón de estudiantes es la referencia del registro de ingreso.</li><li><strong>Personas externas</strong> contiene datos para gestión administrativa; no concede acceso.</li><li>Una visita requiere decisión del personal responsable del instituto.</li><li>Usa <strong>Equipos y recursos</strong> para consultar estado y ubicación.</li></ol></article></div>
                <div class="col-lg-6"><article class="portal-card portal-guide-card"><span class="portal-step-num">04</span><h2>Acceder y pedir ayuda</h2><ol><li>Usa el botón <strong>Acceso</strong> para entrar con tu cuenta.</li><li>Si olvidaste la clave, solicita soporte al correo institucional.</li><li>No compartas tu contraseña ni datos de otras personas.</li></ol><a class="portal-card-link" href="mailto:tramites@institutocajas.edu.pe?subject=Soporte%20AssisControl">Contactar soporte <i class="fa-solid fa-arrow-right"></i></a></article></div>
            </div>
            <div class="portal-callout"><div><strong>¿Necesitas el reglamento oficial de asistencia?</strong><span>Solicítalo al instituto; aquí no publicamos una versión no confirmada.</span></div><a class="portal-btn-quiet" href="mailto:tramites@institutocajas.edu.pe?subject=Solicitud%20de%20reglamento%20de%20asistencia">Solicitar reglamento <i class="fa-regular fa-envelope"></i></a></div>
        </c:when>
        <c:when test="${pagina eq 'justificacion'}">
            <section class="portal-page-heading no-print"><div><span class="portal-eyebrow">Formato institucional</span><h1>Solicitud de justificación.</h1><p>Marca si solicitas justificar una inasistencia o una tardanza. Completa los datos y presenta el formato junto con el sustento por el canal que indique el instituto.</p></div><button class="portal-btn-primary" type="button" onclick="window.print()"><i class="fa-solid fa-download"></i> Imprimir / guardar PDF</button></section>
            <article class="portal-form-sheet"><header><img src="${pageContext.request.contextPath}/assets/images/users/LOGO1.png" alt="Logo del instituto"><div><strong>IESTP ANDRÉS AVELINO CÁCERES DORREGARAY</strong><span>Solicitud de justificación de inasistencia o tardanza</span></div></header><p class="portal-form-date">Cajas, ____ de __________________ de 20____</p><p>Señor(a) Director(a):</p><p>Yo, ________________________________________________________________, identificado(a) con DNI N.° ____________________, estudiante del programa de ________________________________________________, semestre ______ turno __________, solicito se considere la justificación de mi: ☐ inasistencia   ☐ tardanza.</p><div class="portal-form-fields"><label>Fecha y hora del hecho:<span></span></label><label>Motivo:<span></span></label><label>Detalle de la solicitud:<span class="tall"></span></label><label>Documentos que adjunta:<span></span></label></div><p>Declaro que la información presentada es verdadera y adjunto los documentos de sustento correspondientes.</p><div class="portal-signatures"><div>Firma del estudiante<p>DNI: __________________________</p></div><div>Recepción institucional<p>Fecha: ________________________</p></div></div><small>Plantilla de apoyo. La aprobación se rige por el reglamento vigente del instituto.</small></article>
        </c:when>
        <c:otherwise>
            <section class="portal-page-heading"><div><span class="portal-eyebrow">Orientación de matrícula e ingreso</span><h1>¿Tu ficha no aparece como matriculada?</h1><p>El padrón de matrícula lo confirma Administración. Si el sistema muestra “Por verificar” o “No matriculado”, la entrada no se registra hasta que el instituto revise la información.</p></div><a class="portal-btn-quiet" href="${pageContext.request.contextPath}/pagina/programas#consultar-asistencia">Consultar mis asistencias</a></section>
            <section id="matricula" class="portal-card mb-4"><span class="portal-icon"><i class="fa-solid fa-shield-halved"></i></span><h2>Solicita la revisión digital de tu matrícula</h2><p>Envía desde este portal tu DNI por ambos lados, carné y constancia de matrícula. Administración cotejará los documentos con el padrón oficial y actualizará tu ficha desde AssisControl.</p><div class="row g-3 mt-2"><div class="col-md-4"><strong>1. Envía tu solicitud</strong><p>Completa tus datos académicos y adjunta los documentos legibles.</p></div><div class="col-md-4"><strong>2. Guarda tu código privado</strong><p>Consulta el avance con tu código; el sistema no revela estados buscando solo por DNI.</p></div><div class="col-md-4"><strong>3. Personal valida el padrón</strong><p>La aprobación requiere confirmar que tu DNI y programa coincidan con una ficha activa.</p></div></div><a class="portal-btn-primary mt-3" href="${pageContext.request.contextPath}/solicitudes-matricula"><i class="fa-solid fa-cloud-arrow-up me-2"></i>Enviar documentos para revisión</a><p class="small text-muted mt-3 mb-0">La solicitud no es una autorización de ingreso. En la puerta, el personal confirma tu identidad y carné.</p></section>
            <div class="row g-3"><div class="col-lg-5"><section class="portal-card portal-contact-card"><span class="portal-icon"><i class="fa-solid fa-location-dot"></i></span><h2>Atención en el instituto</h2><div class="portal-contact-row"><span class="portal-icon"><i class="fa-solid fa-map-pin"></i></span><div><strong>Instituto</strong><span>San Agustín de Cajas, Huancayo, Junín, Perú</span></div></div><div class="portal-contact-row"><span class="portal-icon"><i class="fa-regular fa-clock"></i></span><div><strong>Horario</strong><span>Lunes a viernes, 8:00 a. m. – 4:30 p. m.</span></div></div></section></div><div class="col-lg-7"><section class="portal-card portal-contact-card"><span class="portal-icon"><i class="fa-solid fa-headset"></i></span><h2>¿Necesitas ayuda?</h2><p>Consulta con el instituto si tus datos académicos, matrícula o marcaciones necesitan revisión.</p><div class="portal-contact-row"><span class="portal-icon"><i class="fa-solid fa-phone"></i></span><div><strong>Teléfono</strong><a href="tel:+51915051041">+51 915 051 041</a></div></div><div class="portal-contact-row"><span class="portal-icon"><i class="fa-regular fa-envelope"></i></span><div><strong>Correo institucional</strong><a href="mailto:tramites@institutocajas.edu.pe?subject=Consulta%20de%20matr%C3%ADcula%20y%20control%20de%20ingreso">tramites@institutocajas.edu.pe</a></div></div></section></div></div>
        </c:otherwise>
    </c:choose>
</div></main>

<footer class="portal-footer"><div class="container portal-container d-flex flex-column flex-md-row justify-content-between align-items-center gap-3"><div><strong>AssisControl</strong><div class="small">Seguimiento de asistencia · IESTP Andrés Avelino Cáceres Dorregaray</div></div><nav class="portal-footer-nav" aria-label="Navegación del pie"><a href="${pageContext.request.contextPath}/pagina/inicio">Inicio</a><a href="${pageContext.request.contextPath}/pagina/nosotros">Nosotros</a><a href="${pageContext.request.contextPath}/pagina/programas">Programas</a><a href="${pageContext.request.contextPath}/pagina/contacto">Contacto</a></nav></div></footer>
<script src="${pageContext.request.contextPath}/assets/libs/bootstrap/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/dni-autocomplete.js"></script>
<c:if test="${pagina eq 'programas'}">
<script>
(() => {
    const context = '${pageContext.request.contextPath}';
    const panel = document.getElementById('portal-estudiante-inline');
    if (!panel) return;
    const title = document.getElementById('student-inline-title');
    const description = document.getElementById('student-inline-description');
    const message = document.getElementById('student-inline-message');
    const registerPane = document.getElementById('student-inline-register');
    const loginPane = document.getElementById('student-inline-login');
    const attendance = document.getElementById('student-inline-attendance');
    const programSelects = [document.getElementById('student-register-program'), document.getElementById('student-login-program')];
    const modeButtons = [...document.querySelectorAll('[data-inline-mode]')];

    function setMessage(text, kind) {
        message.textContent = text || '';
        message.className = 'student-inline-message' + (kind ? ' is-' + kind : '');
        message.hidden = !text;
    }
    function showMode(mode) {
        const loggedIn = !attendance.hidden;
        registerPane.hidden = mode !== 'register' || loggedIn;
        loginPane.hidden = mode !== 'login' || loggedIn;
        modeButtons.forEach(button => button.classList.toggle('is-active', button.dataset.inlineMode === mode));
        title.textContent = mode === 'register' ? 'Crea tu espacio estudiantil' : 'Consulta tus asistencias';
        description.textContent = mode === 'register'
            ? 'Elige tu programa y usa el DNI que figura en tu ficha académica.'
            : 'Ingresa con el programa asociado a tu cuenta. Tus registros solo tú puedes verlos.';
        setMessage('', '');
    }
    function openPanel(mode, program) {
        panel.hidden = false;
        attendance.hidden = true;
        modeButtons.forEach(button => button.hidden = false);
        showMode(mode || 'register');
        if (program) programSelects.forEach(select => { select.value = program; });
        panel.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
    document.querySelectorAll('.student-inline-open').forEach(button => button.addEventListener('click', () => openPanel(button.dataset.mode, button.dataset.program)));
    modeButtons.forEach(button => button.addEventListener('click', () => showMode(button.dataset.inlineMode)));
    document.querySelector('.student-inline-close').addEventListener('click', () => { panel.hidden = true; });

    function appendCell(row, value, className) {
        const cell = document.createElement('td');
        cell.textContent = value == null || value === '' ? '—' : value;
        if (className) cell.className = className;
        row.appendChild(cell);
    }
    function renderAttendance(data) {
        const student = data.estudiante || data;
        const summary = data.resumen || {};
        document.getElementById('student-inline-name').textContent = student.nombreCompleto || student.nombre || 'Estudiante';
        const profile = [student.programa, student.codigo, student.semestre ? 'Semestre ' + student.semestre : '', student.turno].filter(Boolean).join(' · ');
        document.getElementById('student-inline-profile').textContent = profile;
        document.getElementById('student-inline-total').textContent = summary.totalAccesos ?? (data.marcaciones || []).length;
        document.getElementById('student-inline-entries').textContent = summary.totalIngresos ?? '—';
        document.getElementById('student-inline-exits').textContent = summary.totalSalidas ?? '—';
        const tbody = document.getElementById('student-inline-records');
        tbody.replaceChildren();
        const records = data.marcaciones || [];
        if (!records.length) {
            const row = document.createElement('tr');
            const cell = document.createElement('td');
            cell.colSpan = 3;
            cell.className = 'student-inline-empty';
            cell.textContent = 'Aún no hay marcaciones registradas para mostrar.';
            row.appendChild(cell);
            tbody.appendChild(row);
        } else {
            records.forEach(record => {
                const row = document.createElement('tr');
                appendCell(row, record.fecha);
                appendCell(row, record.tipo, 'student-inline-type');
                appendCell(row, record.estado);
                tbody.appendChild(row);
            });
        }
        panel.hidden = false;
        registerPane.hidden = true;
        loginPane.hidden = true;
        attendance.hidden = false;
        modeButtons.forEach(button => button.hidden = true);
        title.textContent = 'Mis asistencias';
        description.textContent = 'Tu historial personal, del registro más reciente al más antiguo.';
        setMessage('', '');
        panel.scrollIntoView({ behavior: 'smooth', block: 'start' });
    }
    async function submitInline(form, successHandler) {
        const select = form.querySelector('select');
        form.querySelector('input[name="programa"]').value = select.value;
        if (!form.reportValidity()) return;
        const submit = form.querySelector('[type="submit"]');
        submit.disabled = true;
        try {
            const response = await fetch(form.action, { method: 'POST', body: new FormData(form), credentials: 'same-origin', headers: { 'X-Portal-Inline': 'true', 'Accept': 'application/json' } });
            const payload = await response.json();
            if (!response.ok || !payload.ok) throw new Error(payload.message || 'No se pudo completar la solicitud.');
            successHandler(payload);
        } catch (error) {
            setMessage(error.message || 'No se pudo conectar. Inténtalo nuevamente.', 'error');
        } finally {
            submit.disabled = false;
        }
    }
    document.getElementById('student-register-form').addEventListener('submit', event => {
        event.preventDefault();
        submitInline(event.currentTarget, payload => {
            setMessage(payload.message || 'Solicitud enviada. El instituto debe validar la cuenta antes de habilitarla.', 'success');
            event.currentTarget.querySelector('input[name="password"]').value = '';
            event.currentTarget.querySelector('input[name="confirmacion"]').value = '';
        });
    });
    document.getElementById('student-login-form').addEventListener('submit', event => {
        event.preventDefault();
        submitInline(event.currentTarget, renderAttendance);
    });
    document.getElementById('student-inline-logout').addEventListener('submit', async event => {
        event.preventDefault();
        try {
            await fetch(event.currentTarget.action, { method: 'POST', body: new FormData(event.currentTarget), credentials: 'same-origin', headers: { 'X-Portal-Inline': 'true', 'Accept': 'application/json' } });
            window.location.assign(context + '/pagina/programas');
        } catch (_) { setMessage('No se pudo cerrar la sesión. Inténtalo nuevamente.', 'error'); }
    });

    if (window.location.hash === '#consultar-asistencia') openPanel('login');
    else if (window.location.hash === '#programas-estudio') document.getElementById('programas-estudio').scrollIntoView({ block: 'start' });

    fetch(context + '/alumnos?inline=true', { credentials: 'same-origin', headers: { 'X-Portal-Inline': 'true', 'Accept': 'application/json' } })
        .then(response => response.ok ? response.json() : null)
        .then(data => { if (data?.ok) renderAttendance(data); })
        .catch(() => {});
})();
</script>
</c:if>
</body>
</html>
