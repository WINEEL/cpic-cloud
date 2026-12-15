<%@ include file="/WEB-INF/jspf/user.jspf" %>
<%
    String pageTitle = "Download File";
    String step = Html.param(request, "step");
    String fileName = Html.param(request, "fileName");
    String owner = Html.param(request, "owner");
    String accessKeyIn = Html.param(request, "accessKey");

    String error = null;
    Map<String, Object> file = null;   // set after step "request"
    String plaintext = null;           // set after step "download"

    if (Html.isPost(request) && step.equals("request")) {
        // Step 1: request the file's credentials (only files of your own group).
        file = Db.one("SELECT owner, file_name, access_key FROM cloud_files WHERE file_name = ? AND owner = ? AND group_id = ?",
                fileName, owner, myGroup);
        if (file == null) error = "No file named \"" + fileName + "\" owned by \"" + owner + "\" exists in your group.";
    } else if (Html.isPost(request) && step.equals("download")) {
        // Step 2: decrypt with the group key, but only with the right secret key.
        Map<String, Object> f = Db.one("SELECT id, ciphertext, access_key FROM cloud_files WHERE file_name = ? AND owner = ? AND group_id = ?",
                fileName, owner, myGroup);
        if (f == null || !java.security.MessageDigest.isEqual(
                String.valueOf(f.get("access_key")).getBytes(), accessKeyIn.getBytes())) {
            Db.update("INSERT INTO attacks (attacker, owner, file_name, type) VALUES (?, ?, ?, 'Wrong Credentials')", myName, owner, fileName);
            error = "Secret key mismatch! This attempt has been recorded.";
        } else {
            try {
                plaintext = Crypto.decrypt((String) f.get("ciphertext"), groupKey);
                Db.update("UPDATE cloud_files SET download_count = download_count + 1 WHERE id = ?", f.get("id"));
                Db.update("INSERT INTO transactions (username, file_name, task) VALUES (?, ?, 'Download')", myName, fileName);
            } catch (java.security.GeneralSecurityException tampered) {
                error = "The cloud copy of this file failed its integrity check (it was modified after upload) "
                      + "and cannot be decrypted. Ask the owner to verify the file, which restores it.";
            }
        }
    }
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<% if (error != null) { %><p class="alert error"><%= Html.h(error) %></p><% } %>

<% if (plaintext != null) { %>
  <div class="card">
    <h2><%= Html.h(fileName) %> <span class="muted">by <%= Html.h(owner) %></span></h2>
    <textarea id="downloaded" rows="14" readonly><%= Html.h(plaintext) %></textarea>
    <div class="actions">
      <button type="button" data-save-from="downloaded" data-save-name="<%= Html.h(fileName) %>">Save to computer</button>
      <a href="<%= ctx %>/user/download.jsp">Download another file</a>
    </div>
  </div>
<% } else if (file != null) { %>
  <div class="card">
    <h2>Credentials</h2>
    <form method="post" class="form">
      <%= Html.csrf(session) %>
      <input type="hidden" name="step" value="download">
      <label>File name <input name="fileName" value="<%= Html.h(file.get("file_name")) %>" readonly></label>
      <label>Owner <input name="owner" value="<%= Html.h(file.get("owner")) %>" readonly></label>
      <label>Secret key <input name="accessKey" value="<%= Html.h(file.get("access_key")) %>" class="mono"></label>
      <div class="actions"><button type="submit">Decrypt &amp; Download</button></div>
    </form>
  </div>
<% } else { %>
  <div class="card">
    <form method="post" class="form">
      <%= Html.csrf(session) %>
      <input type="hidden" name="step" value="request">
      <label>File name <input name="fileName" value="<%= Html.h(fileName) %>" required></label>
      <label>Owner name <input name="owner" value="<%= Html.h(owner) %>" required></label>
      <div class="actions"><button type="submit">Request credentials</button></div>
    </form>
    <p class="muted">Tip: use <a href="<%= ctx %>/user/search.jsp">Search</a> to find files shared by your group.</p>
  </div>
<% } %>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
