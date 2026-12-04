<%@ include file="/WEB-INF/views/layout/head.jspf" %>
<c:set var="activo" value="ventas" />
<link rel="stylesheet" href="${ctx}/assets/css/ventas-pos.css">
<%@ include file="/WEB-INF/views/layout/menu.jspf" %>

<div class="page-header d-flex justify-content-between align-items-center mb-3">
    <div>
        <h3 class="page-title mb-1 fw-bold">Terminal de Ventas (POS)</h3>
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0">
                <li class="breadcrumb-item"><a href="${ctx}/dashboard">Inicio</a></li>
                <li class="breadcrumb-item"><a href="${ctx}/ventas">Ventas</a></li>
                <li class="breadcrumb-item active" aria-current="page">Nueva Venta</li>
            </ol>
        </nav>
    </div>
    <a href="${ctx}/ventas" class="btn btn-outline-secondary rounded-3">
        <i class="fa-solid fa-arrow-left me-1"></i>Volver al Historial
    </a>
</div>

<%-- =====================================================================
     FORMULARIO POS — DOS COLUMNAS
     Izquierda : búsqueda de productos + carrito
     Derecha   : datos del comprobante + totales + pago
     ===================================================================== --%>
<form method="post" action="${ctx}/ventas" id="formVenta" autocomplete="off" novalidate>
    <input type="hidden" name="_csrf"  value="${sessionScope.csrf}">
    <input type="hidden" name="accion" value="registrar">

    <div class="row g-3">

        <%-- ======================== COLUMNA IZQUIERDA ======================== --%>
        <div class="col-12 col-xl-7">

            <%-- Buscador de productos --%>
            <div class="card border-0 shadow-sm rounded-4 mb-3">
                <div class="card-body p-3">
                    <label class="form-label fw-semibold mb-1">
                        <i class="fa-solid fa-magnifying-glass me-1 text-primary"></i>Buscar Producto
                    </label>
                    <div class="input-group">
                        <span class="input-group-text bg-white border-end-0">
                            <i class="fa-solid fa-barcode text-muted"></i>
                        </span>
                        <input type="text" id="buscadorProducto" class="form-control border-start-0"
                               placeholder="Nombre, código o descripción del producto..."
                               autocomplete="off">
                    </div>
                    <%-- Resultados de búsqueda (dropdown dinámico) --%>
                    <div id="resultadosBusqueda" class="pos-resultados d-none mt-1 rounded-3 border shadow-sm bg-white"></div>
                </div>
            </div>

            <%-- Tabla del carrito --%>
            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-header bg-white border-0 pt-3 px-4 pb-0 d-flex justify-content-between">
                    <span class="fw-semibold"><i class="fa-solid fa-cart-shopping me-2 text-primary"></i>Carrito de Venta</span>
                    <button type="button" id="btnLimpiarCarrito" class="btn btn-sm btn-outline-secondary rounded-3">
                        <i class="fa-solid fa-trash-can me-1"></i>Limpiar
                    </button>
                </div>
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table align-middle mb-0" id="tablaCarrito">
                            <thead class="table-light">
                            <tr>
                                <th class="ps-4">Producto</th>
                                <th class="text-center" style="width:120px;">Cantidad</th>
                                <th class="text-end" style="width:110px;">P. Unit.</th>
                                <th class="text-end" style="width:110px;">Subtotal</th>
                                <th class="text-center pe-3" style="width:50px;"></th>
                            </tr>
                            </thead>
                            <tbody id="cuerpoCarrito">
                            <tr id="filaVacia">
                                <td colspan="5">
                                    <div class="text-center py-4 text-muted">
                                        <i class="fa-solid fa-cart-shopping fa-2x mb-2 d-block opacity-25"></i>
                                        <small>Busca y selecciona productos para agregarlos aquí.</small>
                                    </div>
                                </td>
                            </tr>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>

        <%-- ======================== COLUMNA DERECHA ======================== --%>
        <div class="col-12 col-xl-5">
            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-body p-4">
                    <h6 class="fw-bold mb-3 text-dark">
                        <i class="fa-solid fa-file-invoice me-2 text-primary"></i>Datos del Comprobante
                    </h6>

                    <%-- Tipo de comprobante --%>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Tipo de Comprobante</label>
                        <select name="tipoComprobante" id="tipoComprobante" class="form-select">
                            <option value="TICKET"  selected>🎫 Ticket</option>
                            <option value="BOLETA">📋 Boleta</option>
                            <option value="FACTURA">🧾 Factura</option>
                        </select>
                    </div>

                    <%-- Datos del cliente --%>
                    <div class="mb-3">
                        <label for="clienteNombre" class="form-label small fw-semibold">Nombre del Cliente</label>
                        <input type="text" class="form-control" id="clienteNombre" name="clienteNombre"
                               placeholder="Consumidor Final (opcional)" maxlength="150">
                    </div>
                    <div class="mb-3">
                        <label for="clienteDoc" class="form-label small fw-semibold">DNI / RUC</label>
                        <input type="text" class="form-control" id="clienteDoc" name="clienteDoc"
                               placeholder="Número de documento (opcional)" maxlength="20">
                    </div>

                    <hr class="my-3">

                    <%-- Totales --%>
                    <div class="pos-totales mb-3">
                        <div class="d-flex justify-content-between mb-2">
                            <span class="text-muted">Subtotal (sin IGV)</span>
                            <span id="lblSubtotal" class="fw-semibold">S/ 0.00</span>
                        </div>
                        <div class="d-flex justify-content-between mb-2">
                            <span class="text-muted">IGV (18%)</span>
                            <span id="lblIgv" class="fw-semibold">S/ 0.00</span>
                        </div>
                        <div class="d-flex justify-content-between py-2 border-top">
                            <span class="fw-bold fs-5">TOTAL</span>
                            <span id="lblTotal" class="fw-bold fs-5" style="color:#9a3854;">S/ 0.00</span>
                        </div>
                    </div>

                    <hr class="my-3">

                    <%-- Método de pago --%>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Método de Pago</label>
                        <div class="d-flex gap-2">
                            <label class="pos-metodo-btn flex-fill text-center">
                                <input type="radio" name="metodoPago" value="EFECTIVO" class="d-none" checked>
                                <span class="d-block border rounded-3 py-2 px-1 cursor-pointer">
                                    <i class="fa-solid fa-money-bill-wave d-block mb-1 fs-5"></i>
                                    <small>Efectivo</small>
                                </span>
                            </label>
                            <label class="pos-metodo-btn flex-fill text-center">
                                <input type="radio" name="metodoPago" value="TARJETA" class="d-none">
                                <span class="d-block border rounded-3 py-2 px-1 cursor-pointer">
                                    <i class="fa-solid fa-credit-card d-block mb-1 fs-5"></i>
                                    <small>Tarjeta</small>
                                </span>
                            </label>
                            <label class="pos-metodo-btn flex-fill text-center">
                                <input type="radio" name="metodoPago" value="TRANSFERENCIA" class="d-none">
                                <span class="d-block border rounded-3 py-2 px-1 cursor-pointer">
                                    <i class="fa-solid fa-building-columns d-block mb-1 fs-5"></i>
                                    <small>Transf.</small>
                                </span>
                            </label>
                        </div>
                    </div>

                    <%-- Monto recibido (solo efectivo) --%>
                    <div id="grupoEfectivo" class="mb-3">
                        <label for="montoRecibido" class="form-label small fw-semibold">Monto Recibido (S/)</label>
                        <input type="number" step="0.01" min="0" class="form-control text-end"
                               id="montoRecibido" name="montoRecibido" placeholder="0.00">
                        <div class="d-flex justify-content-between mt-2">
                            <span class="text-muted small">Vuelto:</span>
                            <span id="lblVuelto" class="fw-bold small" style="color:#16a34a;">S/ 0.00</span>
                        </div>
                    </div>

                    <%-- Observación --%>
                    <div class="mb-4">
                        <label for="observacion" class="form-label small fw-semibold">Observación</label>
                        <textarea class="form-control" id="observacion" name="observacion"
                                  rows="2" placeholder="Notas adicionales (opcional)" maxlength="500"></textarea>
                    </div>

                    <%-- Botón registrar --%>
                    <button type="submit" id="btnRegistrarVenta"
                            class="btn btn-lg w-100 fw-bold text-white"
                            style="background-color:#9a3854;border-color:#9a3854;" disabled>
                        <i class="fa-solid fa-check-circle me-2"></i>Registrar Venta
                    </button>
                </div>
            </div>
        </div>
    </div>
</form>

<%-- =====================================================================
     CSS INLINE DEL POS
     ===================================================================== --%>
<style>
    .pos-resultados { max-height: 260px; overflow-y: auto; z-index: 1050; }
    .pos-resultado-item { padding: .55rem .9rem; cursor: pointer; border-bottom: 1px solid #f1f5f9; display: flex; justify-content: space-between; align-items: center; }
    .pos-resultado-item:hover { background: #fde3e8; }
    .pos-resultado-item .stock-0 { color: #dc3545; }
    .pos-totales { background: #f8fafc; border-radius: .75rem; padding: 1rem 1.25rem; }
    .pos-metodo-btn input:checked + span { background: #fde3e8; border-color: #9a3854 !important; color: #9a3854; font-weight: 600; }
    .pos-metodo-btn span { transition: all .2s; }
    .pos-metodo-btn span:hover { background: #fde3e8; cursor: pointer; }
    .cursor-pointer { cursor: pointer; }
</style>

<%-- =====================================================================
     JAVASCRIPT DEL POS
     ===================================================================== --%>
<script>
(function () {
    "use strict";

    const CTX           = "${ctx}";
    const TASA_IGV      = 0.18;
    let carrito         = [];          // [{idProducto, codigo, nombre, unidad, precio, cantidad}]
    let debounceTimer   = null;

    // ---- Referencias DOM ----
    const buscador       = document.getElementById("buscadorProducto");
    const resultados     = document.getElementById("resultadosBusqueda");
    const cuerpo         = document.getElementById("cuerpoCarrito");
    const filaVacia      = document.getElementById("filaVacia");
    const btnLimpiar     = document.getElementById("btnLimpiarCarrito");
    const btnRegistrar   = document.getElementById("btnRegistrarVenta");
    const lblSubtotal    = document.getElementById("lblSubtotal");
    const lblIgv         = document.getElementById("lblIgv");
    const lblTotal       = document.getElementById("lblTotal");
    const montoRecibido  = document.getElementById("montoRecibido");
    const lblVuelto      = document.getElementById("lblVuelto");
    const grupoEfectivo  = document.getElementById("grupoEfectivo");

    // ---- BUSCADOR AJAX ----
    buscador.addEventListener("input", function () {
        clearTimeout(debounceTimer);
        const q = this.value.trim();
        if (q.length < 2) { ocultarResultados(); return; }
        debounceTimer = setTimeout(() => buscarProductos(q), 300);
    });

    buscador.addEventListener("keydown", function (e) {
        if (e.key === "Escape") ocultarResultados();
    });

    document.addEventListener("click", function (e) {
        if (!buscador.contains(e.target) && !resultados.contains(e.target)) {
            ocultarResultados();
        }
    });

    function buscarProductos(q) {
        fetch(CTX + "/ventas?accion=buscarProducto&q=" + encodeURIComponent(q))
            .then(r => r.json())
            .then(lista => {
                if (lista.length === 0) {
                    resultados.innerHTML = "<div class='text-muted px-3 py-2 small'>Sin resultados para \"" + escaparHtml(q) + "\"</div>";
                    resultados.classList.remove("d-none");
                    return;
                }
                resultados.innerHTML = lista.map(p => `
                    <div class="pos-resultado-item" data-id="${p.id}" data-codigo="${escaparHtml(p.codigo)}"
                         data-nombre="${escaparHtml(p.nombre)}" data-unidad="${escaparHtml(p.unidadMedida)}"
                         data-precio="${p.precioVenta}" data-stock="${p.stock}">
                        <div>
                            <span class="fw-semibold small">${escaparHtml(p.nombre)}</span>
                            <span class="text-muted ms-2" style="font-size:0.75rem;">${escaparHtml(p.codigo)}</span>
                        </div>
                        <div class="text-end">
                            <div class="fw-bold" style="color:#9a3854;">S/ ${parseFloat(p.precioVenta).toFixed(2)}</div>
                            <div class="small ${p.stock <= 0 ? 'stock-0' : 'text-muted'}">
                                Stock: ${p.stock}
                            </div>
                        </div>
                    </div>`).join("");
                resultados.classList.remove("d-none");

                resultados.querySelectorAll(".pos-resultado-item").forEach(el => {
                    el.addEventListener("click", () => {
                        agregarAlCarrito({
                            idProducto : parseInt(el.dataset.id),
                            codigo     : el.dataset.codigo,
                            nombre     : el.dataset.nombre,
                            unidad     : el.dataset.unidad,
                            precio     : parseFloat(el.dataset.precio),
                            stock      : parseInt(el.dataset.stock)
                        });
                        ocultarResultados();
                        buscador.value = "";
                        buscador.focus();
                    });
                });
            })
            .catch(() => ocultarResultados());
    }

    function ocultarResultados() {
        resultados.classList.add("d-none");
        resultados.innerHTML = "";
    }

    // ---- CARRITO ----
    function agregarAlCarrito(prod) {
        if (prod.stock <= 0) {
            alert("El producto \"" + prod.nombre + "\" está agotado.");
            return;
        }
        const idx = carrito.findIndex(i => i.idProducto === prod.idProducto);
        if (idx >= 0) {
            if (carrito[idx].cantidad >= prod.stock) {
                alert("No hay suficiente stock disponible para \"" + prod.nombre + "\".");
                return;
            }
            carrito[idx].cantidad++;
        } else {
            carrito.push({ ...prod, cantidad: 1 });
        }
        renderCarrito();
    }

    function renderCarrito() {
        if (carrito.length === 0) {
            cuerpo.innerHTML = "";
            cuerpo.appendChild(filaVacia);
            btnRegistrar.disabled = true;
            actualizarTotales(0);
            return;
        }

        // Eliminar fila vacía del DOM si estaba
        if (filaVacia.parentNode) filaVacia.parentNode.removeChild(filaVacia);

        // Limpiar filas previas
        cuerpo.innerHTML = "";

        carrito.forEach((item, idx) => {
            const subtotal = (item.precio * item.cantidad).toFixed(2);
            const tr = document.createElement("tr");
            tr.innerHTML = `
                <td class="ps-4">
                    <div class="fw-semibold small">${escaparHtml(item.nombre)}</div>
                    <div class="text-muted" style="font-size:0.75rem;">${escaparHtml(item.codigo)} · ${escaparHtml(item.unidad)}</div>
                    <input type="hidden" name="item_idProducto" value="${item.idProducto}">
                    <input type="hidden" name="item_precio"     value="${item.precio}">
                </td>
                <td class="text-center">
                    <div class="d-flex align-items-center justify-content-center gap-1">
                        <button type="button" class="btn btn-sm btn-outline-secondary rounded-circle px-2 py-0 btn-dec"
                                data-idx="${idx}" style="font-size:1rem;line-height:1.4;">−</button>
                        <input type="number" name="item_cantidad" value="${item.cantidad}" min="1" max="${item.stock}"
                               class="form-control form-control-sm text-center inp-cantidad"
                               data-idx="${idx}" style="width:55px;">
                        <button type="button" class="btn btn-sm btn-outline-secondary rounded-circle px-2 py-0 btn-inc"
                                data-idx="${idx}" style="font-size:1rem;line-height:1.4;">+</button>
                    </div>
                </td>
                <td class="text-end small">S/ ${item.precio.toFixed(2)}</td>
                <td class="text-end fw-semibold">S/ ${subtotal}</td>
                <td class="text-center pe-3">
                    <button type="button" class="btn btn-sm btn-outline-danger rounded-circle px-2 py-0 btn-quitar"
                            data-idx="${idx}" title="Quitar del carrito">
                        <i class="fa-solid fa-xmark"></i>
                    </button>
                </td>`;
            cuerpo.appendChild(tr);
        });

        // Eventos de botones del carrito
        cuerpo.querySelectorAll(".btn-dec").forEach(b =>
            b.addEventListener("click", () => cambiarCantidad(parseInt(b.dataset.idx), -1)));
        cuerpo.querySelectorAll(".btn-inc").forEach(b =>
            b.addEventListener("click", () => cambiarCantidad(parseInt(b.dataset.idx), +1)));
        cuerpo.querySelectorAll(".btn-quitar").forEach(b =>
            b.addEventListener("click", () => quitarItem(parseInt(b.dataset.idx))));
        cuerpo.querySelectorAll(".inp-cantidad").forEach(inp =>
            inp.addEventListener("change", function () {
                const v = parseInt(this.value);
                const idx = parseInt(this.dataset.idx);
                if (!isNaN(v) && v > 0) {
                    carrito[idx].cantidad = Math.min(v, carrito[idx].stock);
                    renderCarrito();
                }
            }));

        const totalBruto = carrito.reduce((s, i) => s + i.precio * i.cantidad, 0);
        actualizarTotales(totalBruto);
        btnRegistrar.disabled = false;
    }

    function cambiarCantidad(idx, delta) {
        const nvo = carrito[idx].cantidad + delta;
        if (nvo < 1) { quitarItem(idx); return; }
        if (nvo > carrito[idx].stock) { alert("Sin stock suficiente."); return; }
        carrito[idx].cantidad = nvo;
        renderCarrito();
    }

    function quitarItem(idx) {
        carrito.splice(idx, 1);
        renderCarrito();
    }

    btnLimpiar.addEventListener("click", function () {
        if (carrito.length === 0 || !confirm("¿Limpiar el carrito?")) return;
        carrito = [];
        renderCarrito();
    });

    // ---- TOTALES ----
    function actualizarTotales(totalBruto) {
        // totalBruto ya incluye IGV (precio de venta = precio con IGV incluido)
        const igv      = totalBruto * TASA_IGV / (1 + TASA_IGV);
        const subtotal = totalBruto - igv;
        lblSubtotal.textContent = "S/ " + subtotal.toFixed(2);
        lblIgv.textContent      = "S/ " + igv.toFixed(2);
        lblTotal.textContent    = "S/ " + totalBruto.toFixed(2);
        calcularVuelto(totalBruto);
    }

    montoRecibido.addEventListener("input", function () {
        const totalBruto = carrito.reduce((s, i) => s + i.precio * i.cantidad, 0);
        calcularVuelto(totalBruto);
    });

    function calcularVuelto(total) {
        const recibido = parseFloat(montoRecibido.value) || 0;
        const vuelto   = recibido - total;
        lblVuelto.textContent = "S/ " + Math.max(vuelto, 0).toFixed(2);
        lblVuelto.style.color  = vuelto >= 0 ? "#16a34a" : "#dc3545";
    }

    // ---- MÉTODO DE PAGO ----
    document.querySelectorAll("[name='metodoPago']").forEach(radio => {
        radio.addEventListener("change", function () {
            grupoEfectivo.style.display = this.value === "EFECTIVO" ? "" : "none";
        });
    });

    // ---- VALIDACIÓN ANTES DE ENVIAR ----
    document.getElementById("formVenta").addEventListener("submit", function (e) {
        if (carrito.length === 0) {
            e.preventDefault();
            alert("Agrega al menos un producto al carrito.");
        }
    });

    // ---- UTILIDADES ----
    function escaparHtml(s) {
        if (!s) return "";
        return s.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;")
                .replace(/"/g,"&quot;").replace(/'/g,"&#39;");
    }
})();
</script>

<%@ include file="/WEB-INF/views/layout/scripts.jspf" %>
