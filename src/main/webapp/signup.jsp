<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" session="false" %>
<%@ page import="java.util.List,java.util.Locale,java.sql.SQLException,moebox.ProductDao,moebox.ProductDao.Product" %>
<% String activePage = "signup"; String pageTitle = "회원가입"; %>
<%@ include file="/WEB-INF/views/store/request.jspf" %>
<%@ include file="/WEB-INF/views/store/page-start.jspf" %>
<%@ include file="/WEB-INF/views/store/account-dialog.jspf" %>
<%@ include file="/WEB-INF/views/store/page-end.jspf" %>
