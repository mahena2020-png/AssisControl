<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="es"><head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Portal del alumno | AssisControl</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/libs/fontawesome/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/fonts.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/portal.css">
</head>
<body class="portal-body">
<nav class="navbar portal-nav"><div class="container portal-container">
    <a class="navbar-brand portal-brand d-flex align-items-center" href="${pageContext.request.contextPath}/pagina/inicio"><img src="${pageContext.request.contextPath}/assets/images/users/LOGO1.png" alt=""><span class="d-flex flex-column"><strong>AssisControl</strong><small>Portal del alumno</small></span></a>
    <a class="portal-btn-quiet" href="${pageContext.request.contextPath}/pagina/contacto">Ayuda</a>
</div></nav>
<main class="portal-main"><div class="container portal-container">
    <section class="portal-page-heading"><div><span class="portal-eyebrow">Seguimiento personal</span><h1>Consulta tus asistencias.</h1><p>Ingresa con el DNI registrado en el padrón y la contraseña de tu cuenta. Solo podrás consultar tus propias marcaciones.</p></div></section>
    <div class="row g-4 align-items-stretch">
        <div class="col-lg-7"><section class="portal-card h-100 student-login-card"><div class="student-login-card-heading"><span class="portal-icon"><i class="fa-solid fa-user-graduate"></i></span><div><h2>Entrar al portal</h2><p>Acceso seguro a tu seguimiento personal</p></div></div>
            <c:if test="${not empty flashMsg}"><div class="alert alert-danger" role="alert"><c:out value="${flashMsg}"/></div></c:if>
            <form class="student-login-form" method="post" action="${pageContext.request.contextPath}/alumnos">
                <input type="hidden" name="programa" value="${fn:escapeXml(programa)}" />
                <div class="student-field"><label for="dni">DNI</label><input class="form-control" id="dni" name="dni" inputmode="numeric" pattern="[0-9]{8}" maxlength="8" placeholder="Ingresa tu DNI de 8 dígitos" autocomplete="username" required></div>
                <div class="student-field"><label for="password">Contraseña</label><input class="form-control" id="password" name="password" type="password" placeholder="Ingresa tu contraseña" autocomplete="current-password" required></div>
                <button class="portal-btn-primary" type="submit">Ver mis asistencias <i class="fa-solid fa-arrow-right"></i></button>
            </form>
            <div class="portal-callout mt-4"><div><strong>¿Todavía no tienes una cuenta?</strong><span>Solicítala con tu DNI. El personal verificará que pertenezcas al padrón antes de habilitarla.</span></div><a class="portal-btn-quiet" href="${pageContext.request.contextPath}/registro-estudiante">Crear cuenta</a></div>
        </section></div>
        <div class="col-lg-5"><section class="portal-card h-100"><span class="portal-icon"><i class="fa-solid fa-shield-halved"></i></span><h2>Tu información, solo para ti</h2><p>El DNI identifica tu ficha; la contraseña protege el acceso a tus datos. No se muestran asistencias escribiendo solo el DNI.</p><hr><h3>¿No puedes ingresar?</h3><p>Contacta al instituto para verificar tu ficha, activar una solicitud o recuperar el acceso.</p><a class="portal-card-link" href="${pageContext.request.contextPath}/pagina/contacto">Ayuda y justificaciones <i class="fa-solid fa-arrow-right"></i></a></section></div>
    </div>
</div></main>
<footer class="portal-footer"><div class="container portal-container"><strong>AssisControl</strong><span>Portal estudiantil · IESTP Andrés Avelino Cáceres Dorregaray</span></div></footer>
<script>
    const programaElegido = new URLSearchParams(window.location.search).get('programa') || '';
    document.querySelector('input[name="programa"]').value = programaElegido;
</script>
</body></html>
