<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Session Timeout - Banking System</title>
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
        }
        
        .timeout-card {
            background: white;
            padding: 50px;
            border-radius: 15px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.3);
            text-align: center;
            max-width: 500px;
        }
        
        .timeout-card h1 {
            color: #e74c3c;
            font-size: 48px;
            margin-bottom: 20px;
        }
        
        .timeout-card h2 {
            color: #333;
            margin-bottom: 15px;
        }
        
        .timeout-card p {
            color: #666;
            margin-bottom: 30px;
        }
        
        .login-btn {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 15px 40px;
            border: none;
            border-radius: 8px;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
            display: inline-block;
        }
        
        .login-btn:hover {
            transform: translateY(-2px);
            transition: transform 0.2s;
        }
    </style>
</head>
<body>
    <div class="timeout-card">
        <h1>⏰</h1>
        <h2>Session Expired</h2>
        <p>Your session has expired due to inactivity. Please log in again to continue.</p>
        <a href="login.jsp" class="login-btn">Return to Login</a>
    </div>
</body>
</html>