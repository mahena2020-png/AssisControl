<%-- Login: no usa menu.jspf porque todavía no hay sesión iniciada. --%>
<%@ include file="/WEB-INF/views/layout/head.jspf" %>

<!-- Carga de Bootstrap Icons -->
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

<div class="container-fluid login-shell vh-100 p-0 overflow-hidden">
    <div class="row g-0 h-100">
        <!-- Lado Izquierdo: Panel Azul Institucional con Imagen de Fondo (FONDO.jpeg) -->
        <div class="col-lg-6 d-none d-lg-flex flex-column justify-content-between text-white p-5 position-relative overflow-hidden login-brand-panel">

            <!-- Encabezado con Logo (LOGO1.png) y Título -->
            <div class="z-index-1">
                <div class="d-flex align-items-center mb-4">
                    <img src="${ctx}/assets/images/users/LOGO1.png" alt="Logo IESTP" style="width: 110px; height: auto; object-fit: contain;">
                </div>

                <!-- Línea decorativa verde arriba del título -->
                <div style="width: 35px; height: 3px; background-color: #78b9e6; margin-bottom: 12px; border-radius: 2px;"></div>

                <h1 class="fw-bold display-6 mb-2 text-white">
                    Bienvenido a <br>
                    <span style="color: #a9d3f0; font-weight: 800;">AssisControl</span>
                </h1>
                <p class="text-white opacity-90 fs-6 mb-0" style="max-width: 320px; line-height: 1.4;">
                    Control de ingreso y asistencia al instituto
                </p>
            </div>

            <!-- Frase central / Distintivo -->
            <div class="z-index-1 my-auto">
                <div class="d-flex align-items-center">
                    <div class="me-3 text-info">
                        <i class="bi bi-mortarboard fs-1"></i>
                    </div>
                    <div style="border-left: 2px solid rgba(255, 255, 255, 0.3); padding-left: 12px;">
                        <p class="mb-0 fw-semibold text-white">Tu tiempo,</p>
                        <p class="mb-0 text-white opacity-75 small">nuestra prioridad</p>
                    </div>
                </div>
            </div>

            <!-- Pie del panel izquierdo -->
            <div class="z-index-1">
                <p class="small text-white opacity-75 mb-0">IESTP Andrés Avelino Cáceres Dorregaray</p>
            </div>
        </div>

        <!-- Lado Derecho: Formulario de Login -->
        <div class="col-lg-6 d-flex flex-column justify-content-between bg-white p-4 p-md-5 login-form-panel">
            <!-- Soporte superior derecho -->
            <div class="d-flex justify-content-end">
                <a href="#" class="text-decoration-none text-primary small d-flex align-items-center fw-semibold">
                    <i class="bi bi-headset me-1 fs-5"></i> Soporte
                </a>
            </div>

            <!-- Contenedor del Formulario -->
            <div class="mx-auto w-100 login-card">
                <div class="mb-4">
                    <div class="mb-3">
                        <div class="d-inline-flex p-3 rounded-3 bg-primary bg-opacity-10 text-primary">
                            <i class="bi bi-person fs-3"></i>
                        </div>
                    </div>
                    <h2 class="fw-bold text-dark mb-1">Iniciar sesión</h2>
                    <p class="text-muted small">Accede a tu cuenta para continuar.</p>
                </div>

                <form method="post" action="${ctx}/login" data-cargando novalidate>
                    <input type="hidden" name="_csrf" value="${sessionScope.csrf}">

                    <!-- Campo Usuario -->
                    <div class="mb-3">
                        <div class="input-group">
                            <span class="input-group-text bg-light border-0 ps-3 text-muted">
                                <i class="bi bi-person"></i>
                            </span>
                            <input type="text" class="form-control bg-light border-0 py-2" id="usuario" name="usuario" placeholder="Usuario" required autofocus>
                        </div>
                    </div>

                    <!-- Campo Contraseña -->
                    <div class="mb-3">
                        <div class="input-group">
                            <span class="input-group-text bg-light border-0 ps-3 text-muted">
                                <i class="bi bi-lock"></i>
                            </span>
                            <input type="password" class="form-control bg-light border-0 py-2" id="password" name="password" placeholder="Contraseña" required>
                            <span class="input-group-text bg-light border-0 pe-3 text-muted" style="cursor: pointer;" id="togglePassword">
                                <i class="bi bi-eye"></i>
                            </span>
                        </div>
                    </div>

                    <!-- Recordar sesión -->
                    <div class="mb-4 form-check">
                        <input type="checkbox" class="form-check-input" id="recordar">
                        <label class="form-check-label small text-muted fw-semibold" for="recordar">Recordar sesión</label>
                    </div>

                    <!-- Botón de Ingreso -->
                    <button type="submit" class="btn btn-primary w-100 py-2 fw-semibold d-flex align-items-center justify-content-center gap-2 rounded-3">
                        <i class="bi bi-box-arrow-in-right fs-5"></i> Ingresar
                    </button>
                </form>
                <p class="login-student-register text-center mt-3 mb-0">¿Eres estudiante y aún no tienes cuenta? <a href="${ctx}/registro-estudiante">Crea tu cuenta</a></p>
            </div>

            <!-- Pie de página derecho -->
            <div class="text-center">
                <hr class="text-muted opacity-25 mb-3">
                <p class="text-muted small mb-2">IESTP Andrés Avelino Cáceres Dorregaray</p>
                <a href="${ctx}/" class="small text-decoration-none"><i class="bi bi-arrow-left me-1"></i>Volver al portal institucional</a>
            </div>
        </div>
    </div>
</div>

<c:if test="${not empty sessionScope.flashMsg}">
    <div id="flash" data-tipo="${sessionScope.flashTipo}" data-msg="${fn:escapeXml(sessionScope.flashMsg)}"></div>
    <c:remove var="flashMsg" scope="session" />
    <c:remove var="flashTipo" scope="session" />
</c:if>

<script src="${ctx}/assets/libs/bootstrap/js/bootstrap.bundle.min.js"></script>
<script src="${ctx}/assets/libs/sweetalert2/sweetalert2.all.min.js"></script>
<script src="${ctx}/assets/js/app.js"></script>

<script>
    document.addEventListener('DOMContentLoaded', function () {
        const togglePassword = document.querySelector('#togglePassword');
        const passwordInput = document.querySelector('#password');

        if (togglePassword && passwordInput) {
            togglePassword.addEventListener('click', function () {
                const type = passwordInput.getAttribute('type') === 'password' ? 'text' : 'password';
                passwordInput.setAttribute('type', type);

                const icon = this.querySelector('i');
                if (icon) {
                    icon.classList.toggle('bi-eye');
                    icon.classList.toggle('bi-eye-slash');
                }
            });
        }
    });
</script>
</body>
</html>
