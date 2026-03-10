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

@WebServlet("/CloseAccountServlet")
public class CloseAccountServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        
        if (userId == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        String accountIdParam = request.getParameter("accountId");
        
        if (accountIdParam == null) {
            response.sendRedirect("dashboard.jsp");
            return;
        }
        
        int accountId = Integer.parseInt(accountIdParam);
        
        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;
        
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Start transaction
            
            // Verify account belongs to user
            String checkSql = "SELECT balance FROM accounts WHERE account_id = ? AND user_id = ?";
            stmt = conn.prepareStatement(checkSql);
            stmt.setInt(1, accountId);
            stmt.setInt(2, userId);
            rs = stmt.executeQuery();
            
            if (!rs.next()) {
                conn.rollback();
                response.sendRedirect("dashboard.jsp?error=invalid");
                return;
            }
            
            double balance = rs.getDouble("balance");
            
            rs.close();
            stmt.close();
            
            // If balance is not zero, record a final withdrawal
            if (balance > 0) {
                String withdrawalSql = "INSERT INTO transactions (account_id, transaction_type, amount, balance_after, description, reference_number) " +
                                      "VALUES (?, 'WITHDRAWAL', ?, 0, 'Account closure - final withdrawal', ?)";
                stmt = conn.prepareStatement(withdrawalSql);
                stmt.setInt(1, accountId);
                stmt.setDouble(2, balance);
                stmt.setString(3, "CLOSURE" + System.currentTimeMillis());
                stmt.executeUpdate();
                stmt.close();
                
                // Set balance to 0
                String updateBalanceSql = "UPDATE accounts SET balance = 0 WHERE account_id = ?";
                stmt = conn.prepareStatement(updateBalanceSql);
                stmt.setInt(1, accountId);
                stmt.executeUpdate();
                stmt.close();
            }
            
            // Close the account
            String closeSql = "UPDATE accounts SET status = 'CLOSED' WHERE account_id = ?";
            stmt = conn.prepareStatement(closeSql);
            stmt.setInt(1, accountId);
            
            int rows = stmt.executeUpdate();
            
            if (rows > 0) {
                conn.commit(); // Commit transaction
                response.sendRedirect("dashboard.jsp?success=closed");
            } else {
                conn.rollback();
                response.sendRedirect("dashboard.jsp?error=true");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            try {
                if (conn != null) conn.rollback();
            } catch (Exception ex) {
                ex.printStackTrace();
            }
            response.sendRedirect("dashboard.jsp?error=true");
        } finally {
            try {
                if (rs != null) rs.close();
                if (stmt != null) stmt.close();
                if (conn != null) {
                    conn.setAutoCommit(true);
                    conn.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}