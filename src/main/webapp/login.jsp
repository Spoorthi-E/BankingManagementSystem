<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Banking System - Login</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            display: flex;
            justify-content: center;
            align-items: center;
        }
        
        .login-container {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 10px 25px rgba(0,0,0,0.2);
            width: 100%;
            max-width: 400px;
        }
        
        .login-header {
            text-align: center;
            margin-bottom: 30px;
        }
        
        .login-header h1 {
            color: #333;
            font-size: 28px;
            margin-bottom: 10px;
        }
        
        .login-header p {
            color: #666;
            font-size: 14px;
        }
        
        .form-group {
            margin-bottom: 20px;
        }
        
        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #333;
            font-weight: 500;
        }
        
        .form-group input {
            width: 100%;
            padding: 12px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 14px;
            transition: border-color 0.3s;
        }
        
        .form-group input:focus {
            outline: none;
            border-color: #667eea;
        }
        
        .btn-login {
            width: 100%;
            padding: 12px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            border: none;
            border-radius: 5px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            transition: transform 0.2s;
        }
        
        .btn-login:hover {
            transform: translateY(-2px);
        }
        
        .error-message {
            background: #fee;
            color: #c33;
            padding: 10px;
            border-radius: 5px;
            margin-bottom: 20px;
            text-align: center;
            font-size: 14px;
        }
        
        .success-message {
            background: #efe;
            color: #3c3;
            padding: 10px;
            border-radius: 5px;
            margin-bottom: 20px;
            text-align: center;
            font-size: 14px;
        }
        
        .links {
            margin-top: 20px;
            text-align: center;
        }
        
        .links a {
            color: #667eea;
            text-decoration: none;
            font-size: 14px;
            margin: 0 10px;
        }
        
        .links a:hover {
            text-decoration: underline;
        }
        
        .divider {
            text-align: center;
            margin: 20px 0;
            color: #999;
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="login-container">
        <div class="login-header">
            <h1>🏦 Banking System</h1>
            <p>Login to your account</p>
        </div>
        
        <% 
            String error = request.getParameter("error");
            String success = request.getParameter("success");
            String registered = request.getParameter("registered");
            
            if (error != null) {
        %>
            <div class="error-message">
                Invalid username or password!
            </div>
        <% } %>
        
        <% if (success != null) { %>
            <div class="success-message">
                Logged out successfully!
            </div>
        <% } %>
        
        <% if (registered != null) { %>
            <div class="success-message">
                Registration successful! Please login.
            </div>
        <% } %>
        
        <% 
   		 String reset = request.getParameter("reset");
    	if (reset != null && reset.equals("success")) { 
		%>
    	<div class="success-message">
        Password reset successful! Please login with your new password.
   		</div>
		<% } %>
        
        <form action="LoginServlet" method="post">
            <div class="form-group">
                <label for="username">Username</label>
                <input type="text" id="username" name="username" required placeholder="Enter your username">
            </div>
            
            <div class="form-group">
    			<label for="password">Password</label>
    			<div style="position: relative;">
        		<input type="password" id="password" name="password" required placeholder="Enter your password" style="padding-right: 45px;">
       			<span onclick="togglePassword('password', 'toggleIcon1')" style="position: absolute; right: 12px; top: 50%; transform: translateY(-50%); cursor: pointer; font-size: 18px;">
           		👁️
        	</span>
   	 </div>
</div>
            
            <button type="submit" class="btn-login">Login</button>
        </form>
        
        <div class="links">
            <a href="forgot-password.jsp">Forgot Password?</a>
        </div>
        
        <div class="divider">───── OR ─────</div>
        
        <div class="links">
            <a href="register.jsp" style="font-weight: 600;">Create New Account</a>
        </div>
    </div>
    <script>
	function togglePassword(inputId, iconId) {
    var input = document.getElementById(inputId);
    if (input.type === "password") {
        input.type = "text";
    } else {
        input.type = "password";
    }
}
</script>
</body>
</html>