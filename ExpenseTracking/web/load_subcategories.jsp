<%@ page import="java.sql.*" %>

<%
String categoryId = request.getParameter("category_id");

if (categoryId == null || categoryId.equals("")) {
    out.println("<option value=''>-- Select Subcategory --</option>");
    return;
}

try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    Connection con = DriverManager.getConnection(
        "jdbc:mysql://localhost:3306/expense_db", "root", "pass@123"
    );

    PreparedStatement ps = con.prepareStatement(
        "SELECT id, subcategory_name FROM sub_categories WHERE category_id=? ORDER BY subcategory_name"
    );
    ps.setInt(1, Integer.parseInt(categoryId));
    ResultSet rs = ps.executeQuery();

    out.println("<option value=''>-- Select Subcategory --</option>");

    while (rs.next()) {
        out.println("<option value='" + rs.getInt("id") + "'>" + rs.getString("subcategory_name") + "</option>");
    }
    con.close();

} catch (Exception e) {
    out.println("<option>Error Loading</option>");
}
%>
