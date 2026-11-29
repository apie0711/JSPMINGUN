<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" trimDirectiveWhitespaces="true" session="false" %>
<%@ page import="java.util.List,java.util.Locale,java.sql.SQLException,moebox.ProductDao,moebox.ProductDao.Product" %>
<% String activePage = "home"; String pageTitle = "애니 굿즈 쇼핑몰"; %>
<%@ include file="/WEB-INF/views/store/request.jspf" %>
<%@ include file="/WEB-INF/views/store/page-start.jspf" %>
<%@ include file="/WEB-INF/views/store/hero.jspf" %>
<%@ include file="/WEB-INF/views/store/categories.jspf" %>
<%@ include file="/WEB-INF/views/store/products.jspf" %>
<%@ include file="/WEB-INF/views/store/collection.jspf" %>
<%@ include file="/WEB-INF/views/store/page-end.jspf" %>
