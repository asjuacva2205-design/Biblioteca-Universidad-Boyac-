package co.biblioteca.uniboyaca.util;

import java.util.Properties;
import javax.mail.*;
import javax.mail.internet.*;

/**
 * Utilidad para envío de correos electrónicos.
 * Configurar las credenciales de SMTP antes de usar.
 */
public class EmailUtil {

    // Configuración del servidor SMTP (Gmail por defecto)
    // IMPORTANTE: Para producción, mover a variables de entorno o archivo de configuración
    private static final String SMTP_HOST = "smtp.gmail.com";
    private static final String SMTP_PORT = "587";
    private static final String SMTP_USER = "biblioteca.urb.notificaciones@gmail.com"; // Cambiar por tu correo
    private static final String SMTP_PASSWORD = "tu_app_password"; // Usar App Password de Gmail
    
    // Correo del administrador (destinatario de notificaciones)
    private static final String ADMIN_EMAIL = "admin@biblioteca-urb.edu.co"; // Cambiar por el correo del admin

    /**
     * Envía un correo electrónico de notificación
     * @param destinatario Email del destinatario
     * @param asunto Asunto del correo
     * @param contenidoHtml Contenido HTML del correo
     * @return true si se envió correctamente, false en caso contrario
     */
    public static boolean enviarCorreo(String destinatario, String asunto, String contenidoHtml) {
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", SMTP_HOST);
        props.put("mail.smtp.port", SMTP_PORT);

        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(SMTP_USER, SMTP_PASSWORD);
            }
        });

        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(SMTP_USER, "Biblioteca URB - Notificaciones"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(destinatario));
            message.setSubject(asunto);
            message.setContent(contenidoHtml, "text/html; charset=utf-8");
            
            Transport.send(message);
            System.out.println("[EmailUtil] Correo enviado exitosamente a: " + destinatario);
            return true;
        } catch (Exception e) {
            System.err.println("[EmailUtil] Error al enviar correo: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    /**
     * Envía notificación al administrador sobre un nuevo préstamo
     * @param nombreSolicitante Nombre del usuario que solicita el préstamo
     * @param tituloLibro Título del libro solicitado
     * @param urlAplicacion URL base de la aplicación
     * @return true si se envió correctamente
     */
    public static boolean notificarNuevoPrestamo(String nombreSolicitante, String tituloLibro, String urlAplicacion) {
        String asunto = "Nuevo Prestamo Solicitado - Biblioteca URB";
        
        String contenido = """
            <!DOCTYPE html>
            <html>
            <head>
                <style>
                    body { font-family: 'Segoe UI', Arial, sans-serif; background: #f4f0ff; margin: 0; padding: 20px; }
                    .container { max-width: 600px; margin: 0 auto; background: #fff; border-radius: 16px; overflow: hidden; box-shadow: 0 4px 20px rgba(124,58,237,0.15); }
                    .header { background: linear-gradient(135deg, #4c1d95, #7c3aed); padding: 30px; text-align: center; }
                    .header h1 { color: #fff; margin: 0; font-size: 24px; }
                    .header .owl { font-size: 48px; margin-bottom: 10px; display: block; }
                    .content { padding: 30px; }
                    .alert-box { background: linear-gradient(135deg, rgba(245,158,11,0.1), rgba(245,158,11,0.05)); border: 1px solid rgba(245,158,11,0.3); border-radius: 12px; padding: 20px; margin-bottom: 20px; }
                    .alert-box h2 { color: #f59e0b; margin: 0 0 10px 0; font-size: 18px; }
                    .info-item { background: #f8f5ff; border-radius: 8px; padding: 12px 16px; margin-bottom: 10px; }
                    .info-label { color: #6b7280; font-size: 12px; text-transform: uppercase; letter-spacing: 0.5px; }
                    .info-value { color: #1e0a4e; font-size: 16px; font-weight: 600; margin-top: 4px; }
                    .btn { display: inline-block; background: linear-gradient(135deg, #7c3aed, #a855f7); color: #fff; padding: 14px 28px; border-radius: 25px; text-decoration: none; font-weight: 700; margin-top: 20px; }
                    .footer { background: #f8f5ff; padding: 20px; text-align: center; color: #6b7280; font-size: 12px; }
                </style>
            </head>
            <body>
                <div class="container">
                    <div class="header">
                        <span class="owl">&#129417;</span>
                        <h1>Biblioteca URB</h1>
                    </div>
                    <div class="content">
                        <div class="alert-box">
                            <h2>&#128276; Nueva Solicitud de Prestamo</h2>
                            <p style="margin:0;color:#78716c">Se ha recibido una nueva solicitud que requiere tu aprobacion.</p>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Solicitante</div>
                            <div class="info-value">%s</div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Libro Solicitado</div>
                            <div class="info-value">%s</div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Fecha de Solicitud</div>
                            <div class="info-value">%s</div>
                        </div>
                        <p style="color:#4b5563;margin-top:20px">
                            Por favor, ingresa al sistema para revisar y aprobar o rechazar esta solicitud.
                        </p>
                        <center>
                            <a href="%s/dashboard" class="btn">&#128279; Ir al Panel de Administracion</a>
                        </center>
                    </div>
                    <div class="footer">
                        <p>Este es un correo automatico de Biblioteca URB.<br>SENA - Centro CIMM Boyaca - ADSO 2026</p>
                    </div>
                </div>
            </body>
            </html>
            """.formatted(
                nombreSolicitante,
                tituloLibro,
                java.time.LocalDate.now().toString(),
                urlAplicacion
            );
        
        return enviarCorreo(ADMIN_EMAIL, asunto, contenido);
    }

    /**
     * Notifica al usuario que su préstamo fue aprobado
     */
    public static boolean notificarPrestamoAprobado(String emailUsuario, String nombreUsuario, String tituloLibro, String fechaDevolucion) {
        String asunto = "Tu Prestamo fue Aprobado - Biblioteca URB";
        
        String contenido = """
            <!DOCTYPE html>
            <html>
            <head>
                <style>
                    body { font-family: 'Segoe UI', Arial, sans-serif; background: #f4f0ff; margin: 0; padding: 20px; }
                    .container { max-width: 600px; margin: 0 auto; background: #fff; border-radius: 16px; overflow: hidden; box-shadow: 0 4px 20px rgba(124,58,237,0.15); }
                    .header { background: linear-gradient(135deg, #059669, #10b981); padding: 30px; text-align: center; }
                    .header h1 { color: #fff; margin: 0; font-size: 24px; }
                    .content { padding: 30px; }
                    .success-box { background: rgba(52,211,153,0.1); border: 1px solid rgba(52,211,153,0.3); border-radius: 12px; padding: 20px; text-align: center; margin-bottom: 20px; }
                    .success-icon { font-size: 48px; margin-bottom: 10px; }
                    .info-item { background: #f8f5ff; border-radius: 8px; padding: 12px 16px; margin-bottom: 10px; }
                    .info-label { color: #6b7280; font-size: 12px; text-transform: uppercase; }
                    .info-value { color: #1e0a4e; font-size: 16px; font-weight: 600; margin-top: 4px; }
                    .footer { background: #f8f5ff; padding: 20px; text-align: center; color: #6b7280; font-size: 12px; }
                </style>
            </head>
            <body>
                <div class="container">
                    <div class="header">
                        <h1>&#10003; Prestamo Aprobado</h1>
                    </div>
                    <div class="content">
                        <div class="success-box">
                            <div class="success-icon">&#127881;</div>
                            <h2 style="color:#059669;margin:0">Felicidades, %s!</h2>
                            <p style="color:#6b7280;margin:10px 0 0">Tu solicitud de prestamo ha sido aprobada.</p>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Libro</div>
                            <div class="info-value">%s</div>
                        </div>
                        <div class="info-item">
                            <div class="info-label">Fecha de Devolucion</div>
                            <div class="info-value" style="color:#f59e0b">%s</div>
                        </div>
                        <p style="color:#4b5563;margin-top:20px">
                            Recuerda devolver el libro antes de la fecha indicada para evitar multas.
                        </p>
                    </div>
                    <div class="footer">
                        <p>Biblioteca URB - SENA ADSO 2026</p>
                    </div>
                </div>
            </body>
            </html>
            """.formatted(nombreUsuario, tituloLibro, fechaDevolucion);
        
        if (emailUsuario != null && !emailUsuario.isEmpty()) {
            return enviarCorreo(emailUsuario, asunto, contenido);
        }
        return false;
    }
}
