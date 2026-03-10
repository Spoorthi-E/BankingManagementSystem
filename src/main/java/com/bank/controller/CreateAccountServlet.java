package com.bank.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.Random;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.bank.util.DBConnection;

@WebServlet("/CreateAccountServlet")
public class CreateAccountServlet extends HttpServlet {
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
        
        String accountType = request.getParameter("accountType");
        double initialDeposit = Double.parseDouble(request.getParameter("initialDeposit"));
        
        // Validate minimum deposit
        if ((accountType.equals("SAVINGS") && initialDeposit < 500) || 
            (accountType.equals("CURRENT") && initialDeposit < 1000)) {
            response.sendRedirect("create-account.jsp?error=insufficient");
            return;
        }
        
        Connection conn = null;
        PreparedStatement accountStmt = null;
        PreparedStatement transactionStmt = null;
        
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Start transaction
            
            // Generate unique account number
            String accountNumber = generateAccountNumber();
            
            // Insert new account
            String accountSql = "INSERT INTO accounts (account_number, user_id, account_type, balance, status) VALUES (?, ?, ?, ?, 'ACTIVE')";
            accountStmt = conn.prepareStatement(accountSql, PreparedStatement.RETURN_GENERATED_KEYS);
            accountStmt.setString(1, accountNumber);
            accountStmt.setInt(2, userId);
            accountStmt.setString(3, accountType);
            accountStmt.setDouble(4, initialDeposit);
            
            int accountRows = accountStmt.executeUpdate();
            
            if (accountRows > 0) {
                // Get the generated account_id
                ResultSet generatedKeys = accountStmt.getGeneratedKeys();
                int accountId = 0;
                if (generatedKeys.next()) {
                    accountId = generatedKeys.getInt(1);
                }
                generatedKeys.close();
                
                // Record initial deposit transaction
                String transactionSql = "INSERT INTO transactions (account_id, transaction_type, amount, balance_after, description, reference_number) VALUES (?, 'DEPOSIT', ?, ?, ?, ?)";
                transactionStmt = conn.prepareStatement(transactionSql);
                transactionStmt.setInt(1, accountId);
                transactionStmt.setDouble(2, initialDeposit);
                transactionStmt.setDouble(3, initialDeposit);
                transactionStmt.setString(4, "Initial deposit");
                transactionStmt.setString(5, generateReferenceNumber());
                
                transactionStmt.executeUpdate();
                
                conn.commit(); // Commit transaction
                
                // Redirect to dashboard with success
                response.sendRedirect("dashboard.jsp?account=created");
            } else {
                conn.rollback();
                response.sendRedirect("create-account.jsp?error=true");
            }
            
        } catch (Exception e) {
            try {
                if (conn != null) {
                    conn.rollback();
                }
            } catch (Exception ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
            response.sendRedirect("create-account.jsp?error=true");
        } finally {
            try {
                if (accountStmt != null) accountStmt.close();
                if (transactionStmt != null) transactionStmt.close();
                if (conn != null) {
                    conn.setAutoCommit(true);
                    conn.close();
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
    
    // Generate unique 12-digit account number
    private String generateAccountNumber() {
        Random random = new Random();
        long number = 100000000000L + (long)(random.nextDouble() * 900000000000L);
        return String.valueOf(number);
    }
    
    // Generate unique transaction reference number
    private String generateReferenceNumber() {
        return "TXN" + System.currentTimeMillis() + new Random().nextInt(1000);
    }
}
