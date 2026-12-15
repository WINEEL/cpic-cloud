<%@ include file="/WEB-INF/jspf/user.jspf" %>
<%
    String pageTitle = "Upload File";
    String step = Html.param(request, "step");
    String error = null;
    String success = null;
    String fileName = Html.param(request, "fileName");
    String content = request.getParameter("content") == null ? "" : request.getParameter("content");
    @SuppressWarnings("unchecked")
    Map<String, Object> pending = (Map<String, Object>) session.getAttribute("pendingUpload");

    if (Html.isPost(request) && step.equals("preview")) {
        // Step 1 -> 2: encrypt and show the user what will be stored.
        if (!fileName.matches("[\\w .()\\-]{1,100}")) {
            error = "File name may only contain letters, digits, spaces, dots, dashes, underscores and brackets (max 100).";
        } else if (content.isBlank()) {
            error = "The file content is empty.";
        } else if (content.length() > 1_000_000) {
            error = "Files up to 1 MB of text are supported.";
        } else {
            long t0 = System.nanoTime();
            String ciphertext = Crypto.encrypt(content, groupKey);
            pending = new HashMap<>();
            pending.put("fileName", fileName);
            pending.put("ciphertext", ciphertext);
            pending.put("contentHash", Crypto.sha256Hex(content));
            pending.put("bytes", content.getBytes(java.nio.charset.StandardCharsets.UTF_8).length);
            pending.put("encryptNanos", System.nanoTime() - t0);
            session.setAttribute("pendingUpload", pending);
        }
    } else if (Html.isPost(request) && step.equals("confirm")) {
        // Step 2 -> done: sign and store in the cloud and in the owner's copy.
        if (pending == null) {
            error = "Nothing to upload. Please start again.";
        } else {
            long t0 = System.nanoTime();
            String name = (String) pending.get("fileName");
            String ciphertext = (String) pending.get("ciphertext");
            String contentHash = (String) pending.get("contentHash");
            Map<String, Object> dup = Db.one("SELECT owner, file_name FROM cloud_files WHERE group_id = ? AND content_hash = ?", myGroup, contentHash);
            if (Db.count("SELECT COUNT(*) FROM owner_files WHERE owner = ? AND file_name = ?", myName, name) > 0) {
                error = "You already have a file named \"" + name + "\".";
            } else if (dup != null) {
                error = "Data deduplication: identical content already exists in your group's cloud storage (\""
                      + dup.get("file_name") + "\" by " + dup.get("owner") + "). The file was not uploaded again.";
            } else {
                String publicKey = (String) me.get("public_key");
                String privateKey = (String) me.get("private_key");
                if (publicKey == null) {
                    String[] keys = Crypto.newSigningKeys();
                    publicKey = keys[0];
                    privateKey = keys[1];
                    Db.update("UPDATE users SET public_key = ?, private_key = ? WHERE username = ?", publicKey, privateKey, myName);
                }
                String tag = Crypto.sha256Hex(ciphertext);
                String signature = Crypto.sign(tag, privateKey);
                String accessKey = Crypto.token(16);
                Db.tx(c -> {
                    Db.update(c, "INSERT INTO owner_files (owner, file_name, ciphertext, content_hash, tag, signature) VALUES (?, ?, ?, ?, ?, ?)",
                            myName, name, ciphertext, contentHash, tag, signature);
                    Db.update(c, "INSERT INTO cloud_files (owner, group_id, file_name, ciphertext, content_hash, tag, signature, access_key) VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
                            myName, myGroup, name, ciphertext, contentHash, tag, signature, accessKey);
                    Db.update(c, "INSERT INTO transactions (username, file_name, task) VALUES (?, ?, 'Upload')", myName, name);
                    return null;
                });
                double ms = ((Long) pending.get("encryptNanos") + (System.nanoTime() - t0)) / 1_000_000.0;
                int bytes = (Integer) pending.get("bytes");
                double kbps = ms > 0 ? (bytes / 1024.0) / (ms / 1000.0) : 0;
                Db.update("INSERT INTO upload_metrics (owner, file_name, bytes, time_ms, throughput_kbps) VALUES (?, ?, ?, ?, ?)",
                        myName, name, bytes, ms, kbps);
                success = "\"" + name + "\" was encrypted, signed and uploaded. It is waiting for the public verifier.";
            }
            session.removeAttribute("pendingUpload");
            pending = null;
        }
    } else if (Html.isPost(request) && step.equals("cancel")) {
        session.removeAttribute("pendingUpload");
        pending = null;
    }
    boolean showPreview = pending != null && error == null && step.equals("preview");
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<% if (error != null) { %><p class="alert error"><%= Html.h(error) %></p><% } %>
<% if (success != null) { %>
  <p class="alert ok"><%= Html.h(success) %></p>
  <p><a href="<%= ctx %>/user/files.jsp">View my files</a> &middot; <a href="<%= ctx %>/user/upload.jsp">Upload another</a></p>
<% } else if (showPreview) { %>
  <div class="card">
    <h2>Confirm upload</h2>
    <form method="post" class="form">
      <%= Html.csrf(session) %>
      <label>File name <input value="<%= Html.h(pending.get("fileName")) %>" readonly></label>
      <label>Encrypted content (AES-256-GCM with your group key)
        <textarea rows="8" readonly class="mono"><%= Html.h(pending.get("ciphertext")) %></textarea></label>
      <label>Hash code (SHA-256 of the original content)
        <input value="<%= Html.h(pending.get("contentHash")) %>" readonly class="mono"></label>
      <div class="actions">
        <button type="submit" name="step" value="confirm">Upload to cloud</button>
        <button type="submit" name="step" value="cancel" class="secondary">Cancel</button>
      </div>
    </form>
  </div>
<% } else { %>
  <div class="card">
    <form method="post" class="form">
      <%= Html.csrf(session) %>
      <input type="hidden" name="step" value="preview">
      <label>Select a text file <input type="file" accept=".txt,.csv,.md,.json,.xml,.log,text/*" data-load-into="content" data-name-into="fileName"></label>
      <label>File name <input name="fileName" id="fileName" value="<%= Html.h(fileName) %>" required maxlength="100"></label>
      <label>Content <textarea name="content" id="content" rows="12" required><%= Html.h(content) %></textarea></label>
      <div class="actions"><button type="submit">Encrypt</button></div>
    </form>
    <p class="muted">Sample files to try are in the <code>samples/</code> folder of the repository.</p>
  </div>
<% } %>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
