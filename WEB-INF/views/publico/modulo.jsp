<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
    <title>${titulo} | AssisControl</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/libs/fontawesome/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/fonts.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/portal.css">
</head>
<body class="portal-body">
<nav class="navbar navbar-expand-lg fixed-top portal-nav">
    <div class="container portal-container">
        <a class="navbar-brand portal-brand d-flex align-items-center" href="${pageContext.request.contextPath}/pagina/inicio"><img src="${pageContext.request.contextPath}/assets/images/users/LOGO1.png" alt="Logo institucional"><span class="d-flex flex-column"><strong>AssisControl</strong><small>IESTP · Sistema institucional</small></span></a>
        <button class="navbar-toggler portal-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#portalMenu" aria-label="Abrir menú"><i class="fa-solid fa-bars"></i></button>
        <div class="collapse navbar-collapse" id="portalMenu"><ul class="navbar-nav mx-auto">
            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/pagina/inicio">Inicio</a></li>
            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/pagina/nosotros">Nosotros</a></li>
            <li class="nav-item"><a class="nav-link active" href="${pageContext.request.contextPath}/pagina/modulos">Módulos</a></li>
            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/pagina/programas">Programas</a></li>
            <li class="nav-item"><a class="nav-link" href="${pageContext.request.contextPath}/pagina/contacto">Contacto</a></li>
        </ul><a class="portal-login-link" href="${pageContext.request.contextPath}/login"><i class="fa-solid fa-arrow-right-to-bracket"></i> Acceso</a></div>
    </div>
</nav>
<main class="portal-main"><div class="container portal-container">
    <section class="portal-detail-hero">
        <div class="portal-detail-copy">
            <div class="portal-detail-icon"><i class="fa-solid ${icono}"></i></div>
            <div class="portal-detail-kicker mt-3">Módulo de AssisControl</div>
            <h1>${titulo}</h1>
            <p>${resumen}</p>
            <div class="portal-actions"><a class="portal-btn-quiet" href="${pageContext.request.contextPath}/pagina/modulos">Ver otros módulos</a></div>
        </div>
        <aside class="portal-detail-panel"><h2>Qué puedes hacer en este módulo</h2><c:forEach var="item" items="${funciones}"><div class="portal-detail-feature"><i class="fa-solid fa-circle-check"></i><span>${item}</span></div></c:forEach></aside>
    </section>
    <div class="portal-section-title"><div><span class="portal-eyebrow">Uso del módulo</span><h2>De la consulta a la gestión</h2></div></div>
    <div class="row g-3"><div class="col-lg-5"><section class="portal-card h-100"><span class="portal-icon"><i class="fa-solid fa-bullseye"></i></span><h2>¿Para qué sirve?</h2><p>${proposito}</p></section></div><div class="col-lg-7"><section class="portal-card h-100"><span class="portal-icon"><i class="fa-solid fa-route"></i></span><h2>Flujo de trabajo</h2><div class="portal-detail-grid mt-3"><c:forEach var="paso" items="${flujo}" varStatus="estado"><div class="portal-step"><span class="portal-step-num">0${estado.count}</span><p>${paso}</p></div></c:forEach></div></section></div></div>
    <div class="portal-detail-bottom"><a class="portal-text-link" href="${pageContext.request.contextPath}/pagina/modulos"><i class="fa-solid fa-arrow-left me-1"></i> Volver a módulos</a><a class="portal-text-link" href="${pageContext.request.contextPath}/pagina/inicio">Inicio de AssisControl</a></div>
</div></main>
<footer class="portal-footer"><div class="container portal-container d-flex flex-column flex-md-row justify-content-between align-items-center gap-3"><div><strong>AssisControl</strong><div class="small">Gestión institucional del IESTP Andrés Avelino Cáceres Dorregaray</div></div><nav class="portal-footer-nav" aria-label="Navegación del pie"><a href="${pageContext.request.contextPath}/pagina/inicio">Inicio</a><a href="${pageContext.request.contextPath}/pagina/modulos">Módulos</a><a href="${pageContext.request.contextPath}/pagina/contacto">Contacto</a></nav></div></footer>
<script src="${pageContext.request.contextPath}/assets/libs/bootstrap/js/bootstrap.bundle.min.js"></script>
</body></html>
