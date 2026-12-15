<%
    String pageTitle = "Audit Cloud Files";
    String message = null;
    boolean messageOk = true;
    if (Html.isPost(request)) {
        int id = Integer.parseInt(Html.param(request, "id"));
        Map<String, Object> f = Db.one(
            "SELECT f.owner, f.file_name, f.ciphertext, f.signature, u.public_key "
          + "FROM cloud_files f JOIN users u ON u.username = f.owner WHERE f.id = ?", id);
        if (f != null) {
            String owner = (String) f.get("owner");
            String name = (String) f.get("file_name");
            boolean ok = Crypto.verify(Crypto.sha256Hex((String) f.get("ciphertext")),
                    (String) f.get("signature"), (String) f.get("public_key"));
            if (ok) {
                Db.update("UPDATE cloud_files SET status = 'Verified' WHERE id = ?", id);
                Db.update("INSERT INTO verifier_logs (owner, file_name, result, details) VALUES (?, ?, 'Verified', 'Signature valid')", owner, name);
                message = "\"" + name + "\" by " + owner + " is intact. Status set to Verified.";
            } else {
                Db.tx(c -> {
                    Db.update(c, "INSERT INTO verifier_logs (owner, file_name, result, details) VALUES (?, ?, 'Failed', ?)",
                            owner, name, "File attacked! Deleted from the cloud. Please upload it again.");
                    Db.update(c, "DELETE FROM cloud_files WHERE owner = ? AND file_name = ?", owner, name);
                    Db.update(c, "DELETE FROM owner_files WHERE owner = ? AND file_name = ?", owner, name);
                    return null;
                });
                message = "\"" + name + "\" by " + owner + " FAILED the integrity check: it was attacked and has been deleted from the cloud.";
                messageOk = false;
            }
        }
    }
    List<Map<String, Object>> files = Db.query(
        "SELECT id, owner, file_name, status, signature, DATE_FORMAT(uploaded_at, '%d/%m/%Y %H:%i:%s') AS dt "
      + "FROM cloud_files ORDER BY status, uploaded_at DESC");
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<% if (message != null) { %><p class="alert <%= messageOk ? "ok" : "error" %>"><%= Html.h(message) %></p><% } %>

<% if (files.isEmpty()) { %>
  <p class="card">There are no files in the cloud yet.</p>
<% } else { %>
<div class="table-wrap">
<table>
  <thead><tr><th>ID</th><th>Uploader</th><th>File name</th><th>Owner's signature</th><th>Uploaded</th><th>Status</th><th></th></tr></thead>
  <tbody>
  <% for (Map<String, Object> f : files) { boolean v = "Verified".equals(f.get("status")); %>
    <tr>
      <td><%= f.get("id") %></td>
      <td><%= Html.h(f.get("owner")) %></td>
      <td><%= Html.h(f.get("file_name")) %></td>
      <td class="mono" title="<%= Html.h(f.get("signature")) %>"><%= Html.shortH(f.get("signature"), 16) %></td>
      <td><%= Html.h(f.get("dt")) %></td>
      <td><span class="badge <%= v ? "ok" : "wait" %>"><%= Html.h(f.get("status")) %></span></td>
      <td>
        <form method="post">
          <%= Html.csrf(session) %>
          <input type="hidden" name="id" value="<%= f.get("id") %>">
          <button class="small<%= v ? " secondary" : "" %>"><%= v ? "Re-audit" : "Verify" %></button>
        </form>
      </td>
    </tr>
  <% } %>
  </tbody>
</table>
</div>
<% } %>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
