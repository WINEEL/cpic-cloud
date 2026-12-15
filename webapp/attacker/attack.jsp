<%--
  Attacker simulation (public, for the demo). It plays the role of someone who has gained write
  access to cloud storage: it can change the stored ciphertext and even recompute the hash,
  but it cannot forge the owner's signature, so the integrity check will catch the change.
--%><%
    String pageTitle = "Attack a File (demo)";
    String step = Html.param(request, "step");
    String fileName = Html.param(request, "fileName");
    String attacker = Html.param(request, "attacker");
    if (attacker.isEmpty()) attacker = "anonymous";
    if (attacker.length() > 64) attacker = attacker.substring(0, 64);

    List<Map<String, Object>> matches = null;
    Map<String, Object> target = null;
    String done = null;

    if (Html.isPost(request) && step.equals("find")) {
        matches = Db.query("SELECT id, owner, file_name, status FROM cloud_files WHERE file_name LIKE ? ORDER BY file_name, owner",
                "%" + fileName.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%");
    } else if (Html.isPost(request) && step.equals("edit")) {
        target = Db.one("SELECT id, owner, file_name, ciphertext FROM cloud_files WHERE id = ?", Integer.parseInt(Html.param(request, "id")));
    } else if (Html.isPost(request) && step.equals("save")) {
        int id = Integer.parseInt(Html.param(request, "id"));
        String content = request.getParameter("ciphertext") == null ? "" : request.getParameter("ciphertext");
        Map<String, Object> f = Db.one("SELECT owner, file_name, ciphertext FROM cloud_files WHERE id = ?", id);
        if (f != null) {
            if (content.equals(f.get("ciphertext"))) {
                content = content + "Attacked content here";   // make sure something actually changes
            }
            Db.update("UPDATE cloud_files SET ciphertext = ?, tag = ? WHERE id = ?", content, Crypto.sha256Hex(content), id);
            Db.update("INSERT INTO attacks (attacker, owner, file_name, type) VALUES (?, ?, ?, 'Malicious Data Attack')",
                    attacker, f.get("owner"), f.get("file_name"));
            done = "The cloud copy of \"" + f.get("file_name") + "\" (owner " + f.get("owner") + ") has been modified.";
        }
    }
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<% if (done != null) { %>
  <p class="alert error"><%= Html.h(done) %></p>
  <div class="card">
    <p>Now see the attack being detected:</p>
    <ul>
      <li>The <strong>public verifier</strong> audits the file: the signature no longer matches, so the file is removed.</li>
      <li>Or the <strong>owner</strong> runs <em>Verify My File</em>: the cloud copy is restored from the owner's copy.</li>
      <li>Group members trying to <strong>download</strong> it get an integrity failure instead of corrupted data.</li>
    </ul>
    <p><a href="<%= ctx %>/attacker/attack.jsp">Attack another file</a></p>
  </div>
<% } else if (target != null) { %>
  <div class="card">
    <h2>Add malicious content to &quot;<%= Html.h(target.get("file_name")) %>&quot;</h2>
    <p class="muted">This is the encrypted content exactly as stored in the cloud. Change any characters and save.</p>
    <form method="post" class="form">
      <input type="hidden" name="step" value="save">
      <input type="hidden" name="id" value="<%= target.get("id") %>">
      <input type="hidden" name="attacker" value="<%= Html.h(attacker) %>">
      <label>Stored content of <%= Html.h(target.get("owner")) %>'s file
        <textarea name="ciphertext" rows="10" class="mono"><%= Html.h(target.get("ciphertext")) %></textarea></label>
      <div class="actions"><button type="submit" class="danger">Attack</button></div>
    </form>
  </div>
<% } else if (matches != null) { %>
  <% if (matches.isEmpty()) { %>
    <p class="alert error">No file matching &quot;<%= Html.h(fileName) %>&quot; exists in the cloud.</p>
    <p><a href="<%= ctx %>/attacker/attack.jsp">Back</a></p>
  <% } else { %>
  <div class="table-wrap">
  <table>
    <thead><tr><th>File name</th><th>Owner</th><th>Status</th><th></th></tr></thead>
    <tbody>
    <% for (Map<String, Object> m : matches) { %>
      <tr><td><%= Html.h(m.get("file_name")) %></td><td><%= Html.h(m.get("owner")) %></td><td><%= Html.h(m.get("status")) %></td>
        <td><form method="post">
          <input type="hidden" name="step" value="edit">
          <input type="hidden" name="id" value="<%= m.get("id") %>">
          <input type="hidden" name="attacker" value="<%= Html.h(attacker) %>">
          <button class="small danger">Tamper</button></form></td></tr>
    <% } %>
    </tbody>
  </table>
  </div>
  <% } %>
<% } else { %>
  <div class="card">
    <p>Simulates an attacker who can write to cloud storage. Pick a stored file and change its content.</p>
    <form method="post" class="form">
      <input type="hidden" name="step" value="find">
      <label>File name <input name="fileName" value="<%= Html.h(fileName) %>" required></label>
      <label>Your name <input name="attacker" maxlength="64"></label>
      <div class="actions"><button type="submit" class="danger">Find file</button></div>
    </form>
  </div>
<% } %>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
