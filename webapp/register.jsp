<%
    request.setAttribute("nav", "user");
    String pageTitle = "Group User Registration";
    List<Map<String, Object>> groups = Db.query("SELECT id, name FROM user_groups ORDER BY name");
    List<String> errors = new ArrayList<>();
    boolean done = false;

    String username = Html.param(request, "username");
    String email = Html.param(request, "email");
    String mobile = Html.param(request, "mobile");
    String dob = Html.param(request, "dob");
    String gender = Html.param(request, "gender");
    String address = Html.param(request, "address");
    String location = Html.param(request, "location");
    String groupId = Html.param(request, "group");

    if (Html.isPost(request)) {
        String password = request.getParameter("password");
        if (!username.matches("[A-Za-z0-9_.-]{3,32}")) errors.add("Username must be 3-32 letters, digits, dots, dashes or underscores.");
        if (password == null || password.length() < 6) errors.add("Password must be at least 6 characters.");
        if (!email.matches("[^@\\s]+@[^@\\s]+\\.[^@\\s]+")) errors.add("Enter a valid email address.");
        if (!mobile.isEmpty() && !mobile.matches("[0-9+ -]{6,20}")) errors.add("Enter a valid mobile number.");
        if (!dob.isEmpty() && !dob.matches("\\d{4}-\\d{2}-\\d{2}")) errors.add("Enter a valid date of birth.");
        if (!List.of("", "Male", "Female", "Other").contains(gender)) errors.add("Choose a gender from the list.");
        if (address.length() > 500 || location.length() > 100) errors.add("Address or location is too long.");
        boolean groupOk = false;
        for (Map<String, Object> g : groups) if (String.valueOf(g.get("id")).equals(groupId)) groupOk = true;
        if (!groupOk) errors.add("Select your group.");

        byte[] photo = null;
        String photoType = null;
        jakarta.servlet.http.Part part = null;
        try {
            part = request.getPart("photo");
        } catch (IllegalStateException tooLarge) {
            errors.add("Photo is larger than 2 MB.");
        }
        if (part != null && part.getSize() > 0) {
            photoType = part.getContentType();
            if (!List.of("image/png", "image/jpeg", "image/gif", "image/webp").contains(photoType)) {
                errors.add("Photo must be a PNG, JPEG, GIF or WebP image.");
            } else {
                photo = part.getInputStream().readAllBytes();
            }
        }

        if (errors.isEmpty()) {
            if (Db.count("SELECT COUNT(*) FROM users WHERE username = ?", username) > 0) {
                errors.add("That username is already taken.");
            } else {
                Db.update("INSERT INTO users (username, password_hash, email, mobile, dob, gender, address, location, group_id, photo, photo_type) "
                        + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
                        username, Crypto.hashPassword(password), email, mobile,
                        dob.isEmpty() ? null : java.sql.Date.valueOf(dob), gender, address, location,
                        Integer.parseInt(groupId), photo, photoType);
                done = true;
            }
        }
    }
%>
<%@ include file="/WEB-INF/jspf/top.jspf" %>

<% if (done) { %>
  <div class="card narrow">
    <p class="alert ok">Registration successful. Your account is now <strong>waiting for approval</strong> by the Group Manager.</p>
    <p><a href="<%= ctx %>/login.jsp?role=user">Go to Group User login</a></p>
  </div>
<% } else { %>
  <div class="card">
    <% for (String e : errors) { %><p class="alert error"><%= Html.h(e) %></p><% } %>
    <form method="post" action="<%= ctx %>/register.jsp" enctype="multipart/form-data" class="form two-col">
      <label>Username <input name="username" value="<%= Html.h(username) %>" required pattern="[A-Za-z0-9_.\-]{3,32}"></label>
      <label>Password <input name="password" type="password" required minlength="6" autocomplete="new-password"></label>
      <label>Email <input name="email" type="email" value="<%= Html.h(email) %>" required placeholder="name@example.com"></label>
      <label>Mobile <input name="mobile" value="<%= Html.h(mobile) %>"></label>
      <label>Date of birth <input name="dob" type="date" value="<%= Html.h(dob) %>"></label>
      <label>Gender
        <select name="gender">
          <% for (String g : new String[] {"", "Male", "Female", "Other"}) { %>
            <option value="<%= g %>"<%= g.equals(gender) ? " selected" : "" %>><%= g.isEmpty() ? "-- Select --" : g %></option>
          <% } %>
        </select></label>
      <label class="wide">Address <textarea name="address" rows="2"><%= Html.h(address) %></textarea></label>
      <label>Location <input name="location" value="<%= Html.h(location) %>"></label>
      <label>Group
        <select name="group" required>
          <option value="">-- Select group --</option>
          <% for (Map<String, Object> g : groups) { %>
            <option value="<%= g.get("id") %>"<%= String.valueOf(g.get("id")).equals(groupId) ? " selected" : "" %>><%= Html.h(g.get("name")) %></option>
          <% } %>
        </select></label>
      <label class="wide">Profile photo (optional, max 2 MB) <input name="photo" type="file" accept="image/png,image/jpeg,image/gif,image/webp"></label>
      <div class="actions wide"><button type="submit">Register</button> <button type="reset" class="secondary">Reset</button></div>
    </form>
  </div>
<% } %>

<%@ include file="/WEB-INF/jspf/bottom.jspf" %>
