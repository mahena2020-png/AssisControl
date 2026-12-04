<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<!DOCTYPE html><html lang="es"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Crear cuenta de alumno | AssisControl</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/bootstrap.min.css"><link rel="stylesheet" href="${pageContext.request.contextPath}/assets/libs/fontawesome/css/all.min.css"><link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/fonts.css"><link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/portal.css"></head>
<body class="portal-body account-body">
<nav class="account-topbar"><a href="${ctx}/pagina/inicio" class="portal-brand d-flex align-items-center"><img src="${ctx}/assets/images/users/LOGO1.png" alt="Logo institucional"><span class="d-flex flex-column"><strong>AssisControl</strong><small>IESTP · Portal institucional</small></span></a><a href="${ctx}/alumnos" class="portal-login-link">Ya tengo cuenta <i class="fa-solid fa-arrow-right"></i></a></nav>
<main class="account-main"><section class="account-card">
    <span class="portal-eyebrow">Portal del estudiante</span><h1>Crea tu cuenta.</h1>
    <c:if test="${not empty programa}"><p class="account-program-selected">Programa elegido: <strong><c:out value="${programa}"/></strong></p></c:if>
    <p>Regístrate con el DNI de tu ficha para consultar tus asistencias desde tu espacio de alumno, separado del panel de docentes.</p>
    <c:if test="${not empty error}"><div class="account-alert account-alert-error"><c:out value="${error}"/></div></c:if>
    <c:if test="${cuentaExistente}"><div class="account-alert account-alert-info"><strong>Ya existe una cuenta asociada a este DNI.</strong><br>Ingresa al <a href="${ctx}/alumnos">Portal del alumno</a>. Si olvidaste la contraseña, solicita ayuda al instituto.</div></c:if>
    <c:if test="${sinFichaActiva}"><div class="account-alert account-alert-error">No encontramos una ficha activa con ese DNI. Verifica el número o comunícate con el instituto para revisar el padrón.</div></c:if>
    <c:if test="${programaNoCoincide}"><div class="account-alert account-alert-error">El DNI corresponde a otro programa. Elige el programa que aparece en tu ficha académica.</div></c:if>
    <c:if test="${solicitudEnviada}"><div class="account-alert account-alert-success"><strong>Solicitud recibida.</strong><br>Si tu DNI corresponde a una ficha activa sin cuenta, administración revisará la solicitud y activará el acceso luego de validar tu identidad. Si ya tienes una cuenta, ingresa desde el <a href="${ctx}/alumnos">Portal del alumno</a>.</div></c:if>
    <form method="post" action="${ctx}/registro-estudiante" class="account-form" autocomplete="off">
        <input type="hidden" name="_csrf" value="${sessionScope.csrf}">
        <input type="hidden" name="programa" value="${fn:escapeXml(programa)}">
        <label for="dniRegistro">DNI del estudiante</label><input id="dniRegistro" name="dni" inputmode="numeric" autocomplete="off" pattern="[0-9]{8}" maxlength="8" placeholder="8 dígitos" data-autocompletar-dni data-url="${ctx}/consulta-dni" data-estado-objetivo="#estadoDniRegistro" data-vista-objetivo="#vistaDniRegistro" required>
        <small id="estadoDniRegistro" data-estado-dni class="form-text" aria-live="polite">Este DNI debe figurar en el padrón activo del instituto. Será tu usuario de ingreso.</small><small id="vistaDniRegistro" data-vista-dni class="form-text fw-semibold" aria-live="polite"></small>
        <label for="passwordRegistro">Crea una contraseña</label><input id="passwordRegistro" type="password" name="password" minlength="8" autocomplete="new-password" required>
        <label for="confirmacionRegistro">Confirma tu contraseña</label><input id="confirmacionRegistro" type="password" name="confirmacion" minlength="8" autocomplete="new-password" required>
        <button class="portal-btn-primary" type="submit">Crear cuenta de alumno <i class="fa-solid fa-arrow-right"></i></button>
    </form>
    <div class="account-review"><i class="fa-solid fa-shield-halved"></i><span>Las solicitudes quedan inactivas hasta la verificación del personal. Esto evita que alguien consulte la asistencia de otra persona usando solo su DNI.</span></div>
</section></main>
<script>
    const programaElegido = new URLSearchParams(window.location.search).get('programa') || '';
    document.querySelector('input[name="programa"]').value = programaElegido;
</script>
<script>window.contextPath = "${ctx}";</script><script src="${ctx}/assets/js/dni-autocomplete.js"></script>
</body></html>
