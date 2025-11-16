<%@page contentType="text/html" pageEncoding="UTF-8" import="java.sql.*"%>

<!DOCTYPE html>
<html>
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
    <title>Signup</title>
</head>
<body>

<%
String username = request.getParameter("username");
String email = request.getParameter("email");
String password = request.getParameter("password");

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/expense_db", "root", "pass@123"
    );

    // Correct SQL Query
    String query = "INSERT INTO users(username, email, password_hash) VALUES (?, ?, ?)";
    PreparedStatement ps = con.prepareStatement(query);

    // Correct Parameter Mapping
    ps.setString(1, username);
    ps.setString(2, email);
    ps.setString(3, password);

    int rows = ps.executeUpdate();

    if (rows > 0) {
        %>
        <script>
         alert("✅ Registration Successful!");
        window.location.href = "login.html";
        </script>
        <%
    } else {
        out.println("<h2>❌ Registration Failed!</h2>");
        response.sendRedirect("register.html");
    }

    ps.close();
    con.close();
} 
catch (ClassNotFoundException ex) {
    out.println("Driver Error: " + ex.getMessage());
}
catch (SQLException ex) {
    out.println("SQL Error: " + ex.getMessage());
}
%>

</body>
</html>
