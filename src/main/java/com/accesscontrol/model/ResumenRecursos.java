package com.accesscontrol.model;

/**
 * Modelo de datos para las estadísticas y KPI de recursos tecnológicos en AccessControlIESTP.
 * Encapsula métricas clave: total de equipos, equipos agotados y stock total disponible.
 */
public class ResumenRecursos {

    private int totalRecursos;
    private int agotados;
    private int stockTotal;

    public ResumenRecursos() {
        this.totalRecursos = 0;
        this.agotados = 0;
        this.stockTotal = 0;
    }

    public ResumenRecursos(int totalRecursos, int agotados, int stockTotal) {
        this.totalRecursos = totalRecursos;
        this.agotados = agotados;
        this.stockTotal = stockTotal;
    }

    public int getTotalRecursos() {
        return totalRecursos;
    }

    public void setTotalRecursos(int totalRecursos) {
        this.totalRecursos = totalRecursos;
    }

    public int getAgotados() {
        return agotados;
    }

    public void setAgotados(int agotados) {
        this.agotados = agotados;
    }

    public int getStockTotal() {
        return stockTotal;
    }

    public void setStockTotal(int stockTotal) {
        this.stockTotal = stockTotal;
    }
}