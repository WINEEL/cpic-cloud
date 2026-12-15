<%@ include file="/WEB-INF/jspf/user.jspf" %>
<%
    String pageTitle = "My Files";
    List<Map<String, Object>> files = Db.query(
        "SELECT file_name, content_hash, signature, access_key, status, download_count, "
      + "DATE_FORMAT(uploaded_at, '%d/%m/%Y %H:%i:%s') AS dt FROM cloud_files WHERE owner = ? ORDER BY uploaded_at DESC", myName);
    List<Map<String, Object>> notices = Db.query(
        "SELECT file_name, details, DATE_FORMAT(created_at, '%d/%m/%Y %H:%i:%s') AS dt FROM verifier_logs "
      + "WHERE owner = ? AND result = 'Failed' ORDER BY created_at DESC", myName);
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<% if (files.isEmpty()) { %>
  <p class="card">You have not uploaded any files yet. <a href="<%= ctx %>/user/upload.jsp">Upload one</a>.</p>
<% } else { %>
<div class="table-wrap">
<table>
  <thead><tr><th>File name</th><th>Hash code</th><th>Signature</th><th>Secret key</th><th>Status</th><th>Downloads</th><th>Uploaded</th></tr></thead>
  <tbody>
  <% for (Map<String, Object> f : files) { %>
    <tr>
      <td><%= Html.h(f.get("file_name")) %></td>
      <td class="mono" title="<%= Html.h(f.get("content_hash")) %>"><%= Html.shortH(f.get("content_hash"), 16) %></td>
      <td class="mono" title="<%= Html.h(f.get("signature")) %>"><%= Html.shortH(f.get("signature"), 16) %></td>
      <td class="mono"><%= Html.h(f.get("access_key")) %></td>
      <td><span class="badge <%= "Verified".equals(f.get("status")) ? "ok" : "wait" %>"><%= Html.h(f.get("status")) %></span></td>
      <td><%= f.get("download_count") %></td>
      <td><%= Html.h(f.get("dt")) %></td>
    </tr>
  <% } %>
  </tbody>
</table>
</div>
<% } %>

<% if (!notices.isEmpty()) { %>
  <h2>Notices from the public verifier</h2>
  <% for (Map<String, Object> n : notices) { %>
    <p class="alert error"><strong><%= Html.h(n.get("file_name")) %></strong> (<%= Html.h(n.get("dt")) %>): <%= Html.h(n.get("details")) %></p>
  <% } %>
<% } %>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
