<%@ page import="java.sql.*" %>

<%
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("login.html");
        return;
    }

    int expenseId = Integer.parseInt(request.getParameter("id"));

    Connection con = null;
    PreparedStatement ps = null;

    try {
        Class.forName("com.mysql.cj.jdbc.Driver");
        con = DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/expense_db",
            "root",
            "pass@123"
        );

        String sql = "DELETE FROM expenses WHERE id=? AND user_id=?";
        ps = con.prepareStatement(sql);
        ps.setInt(1, expenseId);
        ps.setInt(2, userId);

        ps.executeUpdate();

        response.sendRedirect("expenses.jsp");

    } catch (Exception e) {
        out.println("Error deleting: " + e.getMessage());
    }
%>
