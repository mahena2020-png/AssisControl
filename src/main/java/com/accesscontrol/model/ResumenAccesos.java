package com.accesscontrol.model;

/**
 * DTO con los KPI del módulo de control de accesos y asistencias (usados en las tarjetas estadísticas).
 */
public class ResumenAccesos {

    private int totalAccesos;
    private int totalIngresos;
    private int totalSalidas;

    public ResumenAccesos() {
        this.totalAccesos = 0;
        this.totalIngresos = 0;
        this.totalSalidas = 0;
    }

    public ResumenAccesos(int totalAccesos, int totalIngresos, int totalSalidas) {
        this.totalAccesos = totalAccesos;
        this.totalIngresos = totalIngresos;
        this.totalSalidas = totalSalidas;
    }

    public int getTotalAccesos() { return totalAccesos; }
    public int getTotalIngresos() { return totalIngresos; }
    public int getTotalSalidas() { return totalSalidas; }

    public void setTotalAccesos(int totalAccesos) { this.totalAccesos = totalAccesos; }
    public void setTotalIngresos(int totalIngresos) { this.totalIngresos = totalIngresos; }
    public void setTotalSalidas(int totalSalidas) { this.totalSalidas = totalSalidas; }

    /** Retorna un resumen formateado del estado operativo del día en el instituto */
    public String getResumenFormateado() {
        return String.format("Total: %d (Ingresos: %d | Salidas: %d)", totalAccesos, totalIngresos, totalSalidas);
    }
}