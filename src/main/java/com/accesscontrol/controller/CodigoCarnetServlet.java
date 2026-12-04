package com.accesscontrol.controller;

import com.accesscontrol.dao.EstudianteDAO;
import com.accesscontrol.model.Estudiante;
import com.accesscontrol.model.Usuario;
import com.google.zxing.BarcodeFormat;
import com.google.zxing.EncodeHintType;
import com.google.zxing.oned.Code128Writer;
import com.google.zxing.common.BitMatrix;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import java.util.EnumMap;
import java.util.Map;
import java.awt.image.BufferedImage;
import javax.imageio.ImageIO;

/** Entrega el Code 128 privado del alumno autenticado, únicamente si su matrícula está vigente. */
@WebServlet(name="codigoCarnetServlet",value="/carnet-barra")
public class CodigoCarnetServlet extends HttpServlet {
    private final EstudianteDAO dao=new EstudianteDAO();

    @Override protected void doGet(HttpServletRequest request,HttpServletResponse response)throws IOException{
        Usuario usuario=(Usuario)request.getSession().getAttribute("usuario");
        if(usuario==null||!"Estudiante".equalsIgnoreCase(usuario.getNombreRol())){response.sendError(HttpServletResponse.SC_FORBIDDEN);return;}
        try{
            Estudiante estudiante=dao.obtenerPorDni(usuario.getDni());
            if(estudiante==null||!"MATRICULADO".equals(estudiante.getEstadoMatricula())||estudiante.getCodigoCarnet()==null){response.sendError(HttpServletResponse.SC_FORBIDDEN,"El carné digital se habilita cuando la matrícula está vigente.");return;}
            Map<EncodeHintType,Object> hints=new EnumMap<>(EncodeHintType.class);hints.put(EncodeHintType.MARGIN,18);
            BitMatrix bits=new Code128Writer().encode(estudiante.getCodigoCarnet(),BarcodeFormat.CODE_128,760,168,hints);
            response.setContentType("image/png");response.setHeader("Cache-Control","private, no-store");response.setHeader("X-Content-Type-Options","nosniff");
            BufferedImage image=new BufferedImage(bits.getWidth(),bits.getHeight(),BufferedImage.TYPE_INT_RGB);
            for(int y=0;y<bits.getHeight();y++)for(int x=0;x<bits.getWidth();x++)image.setRGB(x,y,bits.get(x,y)?0xFF172A3A:0xFFFFFFFF);
            ImageIO.write(image,"PNG",response.getOutputStream());
        }catch(SQLException e){response.sendError(HttpServletResponse.SC_SERVICE_UNAVAILABLE,"No se pudo verificar el carné.");}
        catch(IllegalArgumentException e){response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR,"No se pudo generar el código del carné.");}
    }
}
