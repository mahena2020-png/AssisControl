<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    // La página de entrada ahora es una sección independiente del portal.
    response.sendRedirect(request.getContextPath() + "/pagina/inicio");
%>
