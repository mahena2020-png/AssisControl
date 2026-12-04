package com.accesscontrol.controller;

import com.accesscontrol.dao.SolicitudMatriculaDAO;
import com.accesscontrol.model.SolicitudMatricula;
import com.accesscontrol.model.Usuario;
import com.accesscontrol.util.ValidacionNombre;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.nio.file.*;
import java.sql.SQLException;
import java.util.*;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet(name="solicitudMatriculaServlet", value="/solicitudes-matricula")
@MultipartConfig(fileSizeThreshold=1024*1024, maxFileSize=5L*1024*1024, maxRequestSize=22L*1024*1024)
public class SolicitudMatriculaServlet extends HttpServlet {
    private static final Logger LOG=Logger.getLogger(SolicitudMatriculaServlet.class.getName());
    private static final List<String> PROGRAMAS=List.of("Asistencia Administrativa","Diseño y Programación Web","Electricidad Industrial","Electrónica Industrial","Mantenimiento de Maquinaria Pesada","Mecatrónica Automotriz","Mecánica de Producción Industrial","Metalurgia","Tecnología de Análisis Químico");
    private static final Map<String,String> DOCS=Map.of("dniFrente","documento_dni_frente","dniReverso","documento_dni_reverso","carne","documento_carne","constancia","documento_constancia");
    private final SolicitudMatriculaDAO dao=new SolicitudMatriculaDAO();

    @Override protected void doGet(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException {
        req.setAttribute("programas",PROGRAMAS);
        String accion=req.getParameter("accion");
        try {
            if("consultar".equals(accion)) {
                String folio=valor(req.getParameter("folio"));
                SolicitudMatricula s=folio.matches("(?i)[0-9a-f-]{36}")?dao.obtenerPorCodigo(folio):null;
                req.setAttribute("consultaRealizada",true); req.setAttribute("solicitudPublica",s);
                req.getRequestDispatcher("/WEB-INF/views/publico/solicitud-matricula.jsp").forward(req,resp); return;
            }
            if("admin".equals(accion)) {
                Usuario u=(Usuario)req.getSession().getAttribute("usuario");
                if(u==null||!u.isAdministrador()){resp.sendError(403);return;}
                req.setAttribute("solicitudes",dao.listar());
                req.setAttribute("tiposDocumento",List.of("dniFrente","dniReverso","carne","constancia"));
                req.getRequestDispatcher("/WEB-INF/views/solicitud-matricula/admin.jsp").forward(req,resp); return;
            }
            if("archivo".equals(accion)) { descargar(req,resp); return; }
            req.getRequestDispatcher("/WEB-INF/views/publico/solicitud-matricula.jsp").forward(req,resp);
        } catch(SQLException e){LOG.log(Level.SEVERE,"No se pudo consultar solicitudes de matrícula",e);resp.sendError(500,"No se pudo consultar la información.");}
    }

    @Override protected void doPost(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException {
        if("resolver".equals(req.getParameter("accion"))){ resolver(req,resp);return; }
        crear(req,resp);
    }

    private void crear(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException {
        String dni=valor(req.getParameter("dni")), nombre=valor(req.getParameter("nombre")), apellido=valor(req.getParameter("apellido"));
        String programa=valor(req.getParameter("programa")),correo=valor(req.getParameter("correo")).toLowerCase(Locale.ROOT),telefono=valor(req.getParameter("telefono"));
        if(!dni.matches("\\d{8}")||!ValidacionNombre.esValido(nombre)||!ValidacionNombre.esValido(apellido)||!PROGRAMAS.contains(programa)||!correo.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) { req.setAttribute("errorSolicitud","Revisa DNI, nombres, programa y correo. El DNI debe tener 8 dígitos."); form(req,resp);return; }
        if(!"on".equals(req.getParameter("acepto"))){req.setAttribute("errorSolicitud","Debes confirmar que el instituto use estos documentos para verificar tu identidad y matrícula.");form(req,resp);return;}
        Path folder=null; List<Path> written=new ArrayList<>(); boolean saved=false;
        try {
            folder=raizPrivada().resolve(UUID.randomUUID().toString()); Files.createDirectories(folder);
            Map<String,String> rel=new HashMap<>();
            for(String field:DOCS.keySet()) { Part part=req.getPart(field); String ext=validarArchivo(part); if(ext==null)throw new IllegalArgumentException("Adjunta los cuatro documentos en PDF, JPG o PNG (máximo 5 MB cada uno)."); String name=field+"."+ext; Path file=folder.resolve(name); try(var in=part.getInputStream()){Files.copy(in,file,StandardCopyOption.REPLACE_EXISTING);} written.add(file); rel.put(field,raizPrivada().relativize(file).toString().replace('\\','/')); }
            SolicitudMatricula s=new SolicitudMatricula(); String folio=UUID.randomUUID().toString(); s.setCodigo(folio);s.setDni(dni);s.setNombre(nombre);s.setApellido(apellido);s.setPrograma(programa);s.setCorreo(correo);s.setTelefono(telefono);
            dao.crear(s,rel.get("dniFrente"),rel.get("dniReverso"),rel.get("carne"),rel.get("constancia")); saved=true;
            req.setAttribute("folioCreado",folio); req.getRequestDispatcher("/WEB-INF/views/publico/solicitud-matricula.jsp").forward(req,resp);
        } catch(IllegalArgumentException e){req.setAttribute("errorSolicitud",e.getMessage());form(req,resp);}
        catch(SQLException e){LOG.log(Level.WARNING,"No se pudo guardar solicitud de matrícula",e);req.setAttribute("errorSolicitud",e.getMessage()!=null&&e.getMessage().contains("UX_solicitud_matricula_pendiente_dni")?"Ya existe una solicitud pendiente para ese DNI. Usa el código de seguimiento recibido.":"No se pudo guardar la solicitud. Verifica si ya tienes un trámite pendiente.");form(req,resp);}
        finally { if(!saved) borrarDocumentos(written.stream().map(p->raizPrivada().relativize(p).toString()).toList()); }
    }

    private void resolver(HttpServletRequest req,HttpServletResponse resp)throws IOException {
        Usuario u=(Usuario)req.getSession().getAttribute("usuario"); if(u==null||!u.isAdministrador()){resp.sendError(403);return;}
        try {
            long id=Long.parseLong(valor(req.getParameter("id"))); String estado=valor(req.getParameter("estado")); String nota=valor(req.getParameter("observacion"));
            if(!List.of("APROBADA","RECHAZADA").contains(estado)||("RECHAZADA".equals(estado)&&nota.isBlank()))throw new IllegalArgumentException("Elige aprobar o rechazar; para rechazar, explica brevemente el motivo.");
            Map<String,String> paths=dao.rutasPendientes(id); dao.resolver(id,u.getIdUsuario(),estado,nota,null,null); borrarDocumentos(paths.values());
            resp.sendRedirect(req.getContextPath()+"/solicitudes-matricula?accion=admin&resultado="+estado);
        } catch(IllegalArgumentException e){resp.sendRedirect(req.getContextPath()+"/solicitudes-matricula?accion=admin&error=datos");}
        catch(SQLException e){LOG.log(Level.WARNING,"No se pudo resolver solicitud de matrícula",e);resp.sendRedirect(req.getContextPath()+"/solicitudes-matricula?accion=admin&error=revision");}
    }

    private void descargar(HttpServletRequest req,HttpServletResponse resp)throws IOException {
        Usuario u=(Usuario)req.getSession().getAttribute("usuario");if(u==null||!u.isAdministrador()){resp.sendError(403);return;}
        try {
            long id=Long.parseLong(valor(req.getParameter("id")));String tipo=valor(req.getParameter("tipo")); String col=DOCS.get(tipo); if(col==null){resp.sendError(404);return;}
            String rel=dao.rutaDocumento(id,col);if(rel==null){resp.sendError(404);return;}
            Path root=raizPrivada().toAbsolutePath().normalize();Path file=root.resolve(rel).normalize();if(!file.startsWith(root)||!Files.isRegularFile(file)){resp.sendError(404);return;}
            String ext=file.getFileName().toString().toLowerCase(Locale.ROOT);String mime=ext.endsWith(".pdf")?"application/pdf":ext.endsWith(".png")?"image/png":"image/jpeg";
            resp.setContentType(mime);resp.setHeader("X-Content-Type-Options","nosniff");resp.setHeader("Cache-Control","no-store");resp.setHeader("Content-Disposition","attachment; filename=\"Documento-"+tipo+"\"; filename*=UTF-8''Documento-"+tipo+ext.substring(ext.lastIndexOf('.')));
            try(var out=resp.getOutputStream()){Files.copy(file,out);}
        }catch(NumberFormatException|SQLException e){resp.sendError(404);}
    }

    private String validarArchivo(Part p)throws IOException {
        if(p==null||p.getSize()<8||p.getSize()>5L*1024*1024)return null;
        byte[] b;try(var in=p.getInputStream()){b=in.readNBytes(8);}
        if(b.length>=5&&b[0]=='%'&&b[1]=='P'&&b[2]=='D'&&b[3]=='F'&&b[4]=='-')return "pdf";
        if((b[0]&255)==0xFF&&(b[1]&255)==0xD8&&(b[2]&255)==0xFF)return "jpg";
        if((b[0]&255)==0x89&&b[1]=='P'&&b[2]=='N'&&b[3]=='G')return "png";
        return null;
    }
    private Path raizPrivada(){String configured=System.getenv("ASSISCONTROL_PRIVATE_DIR");return Paths.get(configured==null||configured.isBlank()?Paths.get(System.getProperty("java.io.tmpdir"),"assiscontrol-private").toString():configured).toAbsolutePath().normalize();}
    private void borrarDocumentos(Collection<String> paths){Path root=raizPrivada();for(String rel:paths){if(rel==null)continue;try{Path f=root.resolve(rel).normalize();if(f.startsWith(root))Files.deleteIfExists(f);}catch(IOException e){LOG.log(Level.WARNING,"No se pudo limpiar un documento ya revisado",e);}}}
    private void form(HttpServletRequest req,HttpServletResponse resp)throws ServletException,IOException{req.setAttribute("programas",PROGRAMAS);req.getRequestDispatcher("/WEB-INF/views/publico/solicitud-matricula.jsp").forward(req,resp);}
    private String valor(String s){return s==null?"":s.trim();}
}
