<%
    String pageTitle = "All Group Files";
    List<Map<String, Object>> files = Db.query(
        "SELECT f.owner, f.file_name, g.name AS group_name, f.content_hash, f.status, f.download_count, "
      + "DATE_FORMAT(f.uploaded_at, '%d/%m/%Y %H:%i:%s') AS dt "
      + "FROM cloud_files f JOIN user_groups g ON g.id = f.group_id ORDER BY g.name, f.uploaded_at DESC");
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>
<%@ include file="/WEB-INF/jspf/files-table.jspf" %>
<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
