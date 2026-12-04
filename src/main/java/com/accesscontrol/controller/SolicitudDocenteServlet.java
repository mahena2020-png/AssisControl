package com.accesscontrol.controller;

import com.accesscontrol.dao.SolicitudDocenteDAO;
import com.accesscontrol.dao.RegistroAccesoDAO;
import com.accesscontrol.model.Usuario;
import com.accesscontrol.util.Flash;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.nio.file.*;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.*;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet(name="solicitudDocenteServlet",value="/solicitudes-docente")
@MultipartConfig(fileSizeThreshold=1024*1024,maxFileSize=5L*1024*1024,maxRequestSize=6L*1024*1024)
public class SolicitudDocenteServlet extends HttpServlet {
    private static final Logger LOG=Logger.getLogger(SolicitudDocenteServlet.class.getName());
    private static final Set<String> TIPOS=Set.of("DESCARGO_TARDANZA","COMISION_SERVICIO","PAPELETA_SALIDA","LICENCIA_SALUD","OMISION_MARCACION");
    private final SolicitudDocenteDAO dao=new SolicitudDocenteDAO();
    private final RegistroAccesoDAO accesos=new RegistroAccesoDAO();

    @Override protected void doGet(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException{
        Usuario u=usuario(req);boolean admin=u!=null&&u.isAdministrador();String accion=valor(req.getParameter("accion"));
        try{
            if("archivo".equals(accion)){descargar(req,resp,u,admin);return;}
            if("admin".equals(accion)){if(!admin){resp.sendError(403);return;}req.setAttribute("solicitudes",dao.listar(u.getIdUsuario(),true,valor(req.getParameter("estado"))));req.setAttribute("vistaAdmin",true);req.getRequestDispatcher("/WEB-INF/views/docente/solicitudes.jsp").forward(req,resp);return;}
            if(u==null||!"Docente".equalsIgnoreCase(u.getNombreRol())){resp.sendError(403);return;}
            if("exportar".equals(accion)){exportar(resp,accesos.listarPorDniDocente(u.getDni(),fecha(req.getParameter("desde")),fecha(req.getParameter("hasta")),tipo(req.getParameter("tipo"))));return;}
            if("asistencia".equals(valor(req.getParameter("vista")))){
                req.setAttribute("marcaciones",accesos.listarPorDniDocente(u.getDni(),fecha(req.getParameter("desde")),fecha(req.getParameter("hasta")),tipo(req.getParameter("tipo"))));
                req.setAttribute("resumen",accesos.obtenerResumenPorDniDocente(u.getDni()));
                req.getRequestDispatcher("/WEB-INF/views/docente/mi-asistencia.jsp").forward(req,resp);return;
            }
            String estado=valor(req.getParameter("estado"));if(!Set.of("","PENDIENTE","APROBADA","RECHAZADA").contains(estado))estado="";
            req.setAttribute("solicitudes",dao.listar(u.getIdUsuario(),false,estado));req.setAttribute("estadoFiltro",estado);
            req.getRequestDispatcher("/WEB-INF/views/docente/mis-solicitudes.jsp").forward(req,resp);
        }catch(SQLException e){LOG.log(Level.SEVERE,"No se pudo cargar el portal docente",e);resp.sendError(503,"No se pudo consultar la información ahora.");}
    }

    @Override protected void doPost(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException{
        Usuario u=usuario(req);String accion=valor(req.getParameter("accion"));
        if("resolver".equals(accion)){resolver(req,resp,u);return;}
        if(u==null||!"Docente".equalsIgnoreCase(u.getNombreRol())){resp.sendError(403);return;}
        Path guardado=null;
        try{
            String tipo=valor(req.getParameter("tipo")),descripcion=valor(req.getParameter("descripcion")),horas=valor(req.getParameter("horasAfectadas"));LocalDate fecha=LocalDate.parse(valor(req.getParameter("fecha")));
            if(!TIPOS.contains(tipo)||descripcion.length()<10||descripcion.length()>1000||horas.length()>80)throw new IllegalArgumentException("Revisa el tipo, la fecha, las horas y el detalle del trámite.");
            String rawId=valor(req.getParameter("idMarcacion"));Integer id=null;if(!rawId.isBlank()){id=Integer.valueOf(rawId);if(id<1)throw new IllegalArgumentException("Selecciona una marcación válida.");}
            Part archivo=req.getPart("sustento");String relativo=null;
            if(archivo!=null&&archivo.getSize()>0){String ext=extensionValida(archivo);if(ext==null)throw new IllegalArgumentException("El sustento debe ser un PDF, JPG o PNG válido de hasta 5 MB.");Path folder=raizPrivada().resolve("solicitudes-docente");Files.createDirectories(folder);String nombre=UUID.randomUUID()+"."+ext;guardado=folder.resolve(nombre);try(var in=archivo.getInputStream();var out=Files.newOutputStream(guardado,StandardOpenOption.CREATE_NEW)){in.transferTo(out);}relativo=raizPrivada().relativize(guardado).toString().replace('\\','/');}
            dao.crear(u.getIdUsuario(),u.getDni(),id,tipo,fecha,horas.isBlank()?null:horas,descripcion,relativo);Flash.exito(req,"Tu trámite fue enviado a Administración para revisión.");
        }catch(IllegalArgumentException e){borrar(guardado);Flash.error(req,e.getMessage());}
        catch(SQLException e){borrar(guardado);LOG.log(Level.WARNING,"No se pudo registrar la solicitud docente",e);Flash.error(req,"No se pudo enviar. Verifica la fecha y la marcación vinculada.");}
        resp.sendRedirect(req.getContextPath()+"/solicitudes-docente");
    }

    private void resolver(HttpServletRequest req,HttpServletResponse resp,Usuario u)throws IOException{
        if(u==null||!u.isAdministrador()){resp.sendError(403);return;}
        try{long id=Long.parseLong(valor(req.getParameter("id")));String estado=valor(req.getParameter("estado"));String respuesta=valor(req.getParameter("respuesta"));if(!Set.of("APROBADA","RECHAZADA").contains(estado)||respuesta.length()>500||("RECHAZADA".equals(estado)&&respuesta.isBlank()))throw new IllegalArgumentException();dao.resolver(id,u.getIdUsuario(),estado,respuesta);Flash.exito(req,"Solicitud actualizada.");}
        catch(IllegalArgumentException e){Flash.error(req,"Revisa el estado y la respuesta antes de guardar.");}
        catch(SQLException e){LOG.log(Level.WARNING,"No se pudo resolver solicitud docente",e);Flash.error(req,"La solicitud ya fue resuelta o no se pudo actualizar.");}
        resp.sendRedirect(req.getContextPath()+"/solicitudes-docente?accion=admin");
    }

    private void descargar(HttpServletRequest req,HttpServletResponse resp,Usuario u,boolean admin)throws IOException{
        if(u==null){resp.sendError(403);return;}try{long id=Long.parseLong(valor(req.getParameter("id")));String rel=dao.obtenerArchivo(id,u.getIdUsuario(),admin);if(rel==null){resp.sendError(404);return;}Path root=raizPrivada().toAbsolutePath().normalize(),file=root.resolve(rel).normalize();if(!file.startsWith(root)||!Files.isRegularFile(file)){resp.sendError(404);return;}String n=file.getFileName().toString().toLowerCase(Locale.ROOT);String mime=n.endsWith(".pdf")?"application/pdf":n.endsWith(".png")?"image/png":"image/jpeg";resp.setContentType(mime);resp.setHeader("X-Content-Type-Options","nosniff");resp.setHeader("Cache-Control","no-store");resp.setHeader("Content-Disposition","attachment; filename=\"Sustento-"+id+(mime.equals("application/pdf")?".pdf":".jpg")+"\"");try(var out=resp.getOutputStream()){Files.copy(file,out);}}catch(NumberFormatException|SQLException e){resp.sendError(404);}
    }

    private String extensionValida(Part p)throws IOException{if(p.getSize()<8||p.getSize()>5L*1024*1024)return null;byte[] b;try(var in=p.getInputStream()){b=in.readNBytes(8);}if(b.length>=5&&b[0]=='%'&&b[1]=='P'&&b[2]=='D'&&b[3]=='F'&&b[4]=='-')return "pdf";if((b[0]&255)==255&&(b[1]&255)==216&&(b[2]&255)==255)return "jpg";if((b[0]&255)==137&&b[1]=='P'&&b[2]=='N'&&b[3]=='G')return "png";return null;}
    private LocalDate fecha(String s){try{return s==null||s.isBlank()?null:LocalDate.parse(s);}catch(Exception e){return null;}}
    private String tipo(String s){return s!=null&&Set.of("INGRESO","SALIDA").contains(s)?s:"";}
    private void exportar(HttpServletResponse resp,java.util.List<com.accesscontrol.model.RegistroAcceso> lista)throws IOException{resp.setContentType("text/csv; charset=UTF-8");resp.setHeader("Content-Disposition","attachment; filename=mi-asistencia.csv");var w=resp.getWriter();w.write("Fecha y hora,Movimiento,Estado\r\n");for(var a:lista)w.write(csv(a.getFechaFormateada())+","+csv(a.getTipoAcceso())+","+csv(a.getEstado())+"\r\n");w.flush();}
    private String csv(String s){return "\""+(s==null?"":s.replace("\"","\"\""))+"\"";}
    private Usuario usuario(HttpServletRequest r){return(Usuario)r.getSession().getAttribute("usuario");}
    private String valor(String s){return s==null?"":s.trim();}
    private Path raizPrivada(){String c=System.getenv("ASSISCONTROL_PRIVATE_DIR");return Paths.get(c==null||c.isBlank()?Paths.get(System.getProperty("java.io.tmpdir"),"assiscontrol-private").toString():c).toAbsolutePath().normalize();}
    private void borrar(Path p){if(p!=null)try{Files.deleteIfExists(p);}catch(IOException e){LOG.log(Level.WARNING,"No se pudo borrar sustento temporal",e);}}
}
