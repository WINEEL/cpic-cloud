<%@ include file="/WEB-INF/jspf/user.jspf" %>
<%
    String pageTitle = "Verify My File (Public Integrity Checking)";
    String fileName = Html.param(request, "fileName");
    List<Map<String, Object>> mine = Db.query("SELECT file_name FROM owner_files WHERE owner = ? ORDER BY file_name", myName);

    String outcome = null;      // "missing" | "secure" | "restored"
    String cloudTag = null, ownerTag = null;
    if (Html.isPost(request)) {
        Map<String, Object> cloud = Db.one("SELECT ciphertext, signature FROM cloud_files WHERE owner = ? AND file_name = ?", myName, fileName);
        Map<String, Object> own = Db.one("SELECT ciphertext, tag, signature FROM owner_files WHERE owner = ? AND file_name = ?", myName, fileName);
        if (cloud == null || own == null) {
            outcome = "missing";
        } else {
            cloudTag = Crypto.sha256Hex((String) cloud.get("ciphertext"));
            ownerTag = (String) own.get("tag");
            boolean signatureOk = Crypto.verify(cloudTag, (String) cloud.get("signature"), (String) me.get("public_key"));
            if (signatureOk && cloudTag.equals(ownerTag)) {
                outcome = "secure";
            } else {
                // The cloud copy was modified: restore it from the data owner's copy.
                Db.update("UPDATE cloud_files SET ciphertext = ?, tag = ?, signature = ? WHERE owner = ? AND file_name = ?",
                        own.get("ciphertext"), ownerTag, own.get("signature"), myName, fileName);
                Db.update("INSERT INTO transactions (username, file_name, task) VALUES (?, ?, 'Restored')", myName, fileName);
                outcome = "restored";
            }
        }
    }
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<div class="card">
  <p>The cloud copy is hashed again (SHA-256) and checked against the signature you made when uploading.
  If they do not match, the file was modified in the cloud and is restored from your own copy.</p>
  <form method="post" class="form inline">
    <%= Html.csrf(session) %>
    <label>File
      <select name="fileName" required>
        <option value="">-- Select one of your files --</option>
        <% for (Map<String, Object> f : mine) { String n = (String) f.get("file_name"); %>
          <option<%= n.equals(fileName) ? " selected" : "" %>><%= Html.h(n) %></option>
        <% } %>
      </select></label>
    <button type="submit">Verify</button>
  </form>
</div>

<% if ("missing".equals(outcome)) { %>
  <p class="alert error">&quot;<%= Html.h(fileName) %>&quot; was not found in the cloud server.</p>
<% } else if ("secure".equals(outcome)) { %>
  <p class="alert ok"><strong>&quot;<%= Html.h(fileName) %>&quot; is secure.</strong> The cloud copy matches your signature.</p>
  <dl class="facts"><dt>Hash of cloud copy</dt><dd class="mono"><%= Html.h(cloudTag) %></dd></dl>
<% } else if ("restored".equals(outcome)) { %>
  <p class="alert error"><strong>&quot;<%= Html.h(fileName) %>&quot; was attacked!</strong> The cloud copy did not match your signature.
    It has been recovered from your data-owner copy.</p>
  <dl class="facts">
    <dt>Hash of tampered cloud copy</dt><dd class="mono"><%= Html.h(cloudTag) %></dd>
    <dt>Hash of your copy (restored)</dt><dd class="mono"><%= Html.h(ownerTag) %></dd>
  </dl>
<% } %>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
