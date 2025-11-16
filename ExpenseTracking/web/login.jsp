<%@page contentType="text/html" pageEncoding="UTF-8" import="java.sql.*"%>

<!DOCTYPE html>
<html>
<head>
    <title>Login - Expense Tracker</title>

    <!-- Bootstrap -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">

    <link rel="stylesheet" href="assets/css/style.css">
</head>

<body>
       
<%
String email = request.getParameter("email");
String password = request.getParameter("password");

Connection con = null;
PreparedStatement ps = null;
ResultSet rs = null;

try { 
    Class.forName("com.mysql.cj.jdbc.Driver");
    con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/expense_db",
            "root",
            "pass@123"
        );

    ps = con.prepareStatement("SELECT * FROM users WHERE email=? AND password_hash=?");
    ps.setString(1, email);
    ps.setString(2, password);

    rs = ps.executeQuery();

    if (rs.next()) {

        // Store session
        int userId = rs.getInt("id");   // DB column name: id
        session.setAttribute("userId", userId); // STORE USER ID IN SESSION
        session.setAttribute("email", rs.getString("email"));
        session.setAttribute("password", rs.getString("password_hash"));

        response.sendRedirect("dashboard.jsp");

    } else {
%>
        <script>
            alert("Invalid email or password!");
            window.location.href = "login.html";
        </script>
<%
    }

} catch (Exception e) {
    out.println("Error: " + e.getMessage());
} finally {
    try { if (rs != null) rs.close(); } catch (Exception ex) {}
    try { if (ps != null) ps.close(); } catch (Exception ex) {}
    try { if (con != null) con.close(); } catch (Exception ex) {}
}
%>

    </body>
</html>
