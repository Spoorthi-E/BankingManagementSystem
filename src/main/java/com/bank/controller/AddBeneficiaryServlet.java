package com.bank.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.bank.util.DBConnection;

@WebServlet("/AddBeneficiaryServlet")
public class AddBeneficiaryServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        
        // Check if user is logged in
        if (userId == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        String beneficiaryName = request.getParameter("beneficiaryName");
        String accountNumber = request.getParameter("accountNumber");
        String nickName = request.getParameter("nickName");
        
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            
            // Check if account exists and is active
            String checkAccountSql = "SELECT account_id, account_type, user_id FROM accounts WHERE account_number = ? AND status = 'ACTIVE'";
            stmt = conn.prepareStatement(checkAccountSql);
            stmt.setString(1, accountNumber);
            rs = stmt.executeQuery();
            
            if (!rs.next()) {
                response.sendRedirect("manage-beneficiaries.jsp?error=invalid");
                return;
            }
            
            int accountUserId = rs.getInt("user_id");
            String accountType = rs.getString("account_type");
            
            // Check if trying to add own account
            if (accountUserId == userId) {
                response.sendRedirect("manage-beneficiaries.jsp?error=self");
                return;
            }
            
            rs.close();
            stmt.close();
            
            // Check if beneficiary already exists
            String checkDuplicateSql = "SELECT beneficiary_id FROM beneficiaries WHERE user_id = ? AND account_number = ?";
            stmt = conn.prepareStatement(checkDuplicateSql);
            stmt.setInt(1, userId);
            stmt.setString(2, accountNumber);
            rs = stmt.executeQuery();
            
            if (rs.next()) {
                response.sendRedirect("manage-beneficiaries.jsp?error=duplicate");
                return;
            }
            
            rs.close();
            stmt.close();
            
            // Add beneficiary
            String insertSql = "INSERT INTO beneficiaries (user_id, beneficiary_name, account_number, account_type, nick_name) VALUES (?, ?, ?, ?, ?)";
            stmt = conn.prepareStatement(insertSql);
            stmt.setInt(1, userId);
            stmt.setString(2, beneficiaryName);
            stmt.setString(3, accountNumber);
            stmt.setString(4, accountType);
            stmt.setString(5, nickName);
            
            int rows = stmt.executeUpdate();
            
            if (rows > 0) {
                response.sendRedirect("manage-beneficiaries.jsp?success=added");
            } else {
                response.sendRedirect("manage-beneficiaries.jsp?error=true");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("manage-beneficiaries.jsp?error=true");
        } finally {
            try {
                if (rs != null) rs.close();
                if (stmt != null) stmt.close();
                if (conn != null) conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}