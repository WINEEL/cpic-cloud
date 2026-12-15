<%
    String pageTitle = "Audit Log";
    List<Map<String, Object>> logs = Db.query(
        "SELECT owner, file_name, result, details, DATE_FORMAT(created_at, '%d/%m/%Y %H:%i:%s') AS dt "
      + "FROM verifier_logs ORDER BY created_at DESC, id DESC");
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<% if (logs.isEmpty()) { %>
  <p class="card">No audits have been run yet.</p>
<% } else { %>
<div class="table-wrap">
<table>
  <thead><tr><th>Date</th><th>Owner</th><th>File name</th><th>Result</th><th>Details</th></tr></thead>
  <tbody>
  <% for (Map<String, Object> l : logs) { %>
    <tr>
      <td><%= Html.h(l.get("dt")) %></td>
      <td><%= Html.h(l.get("owner")) %></td>
      <td><%= Html.h(l.get("file_name")) %></td>
      <td><span class="badge <%= "Verified".equals(l.get("result")) ? "ok" : "bad" %>"><%= Html.h(l.get("result")) %></span></td>
      <td><%= Html.h(l.get("details")) %></td>
    </tr>
  <% } %>
  </tbody>
</table>
</div>
<% } %>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
