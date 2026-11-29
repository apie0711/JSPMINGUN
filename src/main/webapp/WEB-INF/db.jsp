<%@ page pageEncoding="UTF-8" %>
<%@ page import="java.sql.Connection,java.sql.DriverManager,java.sql.SQLException,java.io.IOException,java.io.InputStream,java.nio.file.Files,java.nio.file.Path,java.util.Properties" %>
<%!
private Connection openDatabase() throws SQLException {
    return moebox.Database.open();
}
%>
