<%@ page import="java.sql.*" %>

<%
Integer userId = (Integer) session.getAttribute("userId");
if (userId == null) {
    response.sendRedirect("login.html");
    return;
}

int id = Integer.parseInt(request.getParameter("id"));
String date = request.getParameter("date");
int categoryId = Integer.parseInt(request.getParameter("category_id"));

String subCat = request.getParameter("subcategory_id");
Integer subCategoryId = (subCat == null || subCat.equals("")) ? null : Integer.parseInt(subCat);

double amount = Double.parseDouble(request.getParameter("amount"));
String note = request.getParameter("note");

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/expense_db","root","pass@123"
    );

    PreparedStatement ps = con.prepareStatement(
        "UPDATE expenses SET expense_date=?, category_id=?, subcategory_id=?, amount=?, note=? WHERE id=? AND user_id=?"
    );

    ps.setString(1, date);
    ps.setInt(2, categoryId);

    if (subCategoryId == null)
        ps.setNull(3, java.sql.Types.INTEGER);
    else
        ps.setInt(3, subCategoryId);

    ps.setDouble(4, amount);
    ps.setString(5, note);
    ps.setInt(6, id);
    ps.setInt(7, userId);

    ps.executeUpdate();
    con.close();

    response.sendRedirect("expenses.jsp");

} catch (Exception e) {
    out.println("Error updating: " + e.getMessage());
}
%>
