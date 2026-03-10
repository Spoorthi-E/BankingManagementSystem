package com.bank.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

import com.bank.util.DBConnection;

@WebServlet("/DeleteBeneficiaryServlet")
public class DeleteBeneficiaryServlet extends HttpServlet {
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
        
        String beneficiaryIdParam = request.getParameter("beneficiaryId");
        
        if (beneficiaryIdParam == null) {
            response.sendRedirect("manage-beneficiaries.jsp");
            return;
        }
        
        int beneficiaryId = Integer.parseInt(beneficiaryIdParam);
        
        Connection conn = null;
        PreparedStatement stmt = null;
        
        try {
            conn = DBConnection.getConnection();
            
            // Delete beneficiary (only if it belongs to the logged-in user)
            String deleteSql = "DELETE FROM beneficiaries WHERE beneficiary_id = ? AND user_id = ?";
            stmt = conn.prepareStatement(deleteSql);
            stmt.setInt(1, beneficiaryId);
            stmt.setInt(2, userId);
            
            int rows = stmt.executeUpdate();
            
            if (rows > 0) {
                response.sendRedirect("manage-beneficiaries.jsp?success=deleted");
            } else {
                response.sendRedirect("manage-beneficiaries.jsp?error=true");
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("manage-beneficiaries.jsp?error=true");
        } finally {
            try {
                if (stmt != null) stmt.close();
                if (conn != null) conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}
