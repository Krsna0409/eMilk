<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Login — eMilk ATM System</title>

    <!-- Bootstrap 5 -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"/>
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css"/>
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>

    <style>
        :root {
            --em-blue: #0d6efd;
            --em-teal: #0dcaf0;
            --em-dark: #0a0f1e;
        }
        body {
            font-family: 'Inter', sans-serif;
            background: linear-gradient(135deg, var(--em-dark) 0%, #0d2137 50%, #001a2c 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
        }
        /* Animated background blobs */
        body::before, body::after {
            content: '';
            position: fixed;
            border-radius: 50%;
            filter: blur(80px);
            opacity: 0.15;
            animation: float 8s ease-in-out infinite alternate;
        }
        body::before {
            width: 400px; height: 400px;
            background: var(--em-blue);
            top: -100px; left: -100px;
        }
        body::after {
            width: 350px; height: 350px;
            background: var(--em-teal);
            bottom: -80px; right: -80px;
            animation-delay: -4s;
        }
        @keyframes float {
            from { transform: translate(0,0) scale(1); }
            to   { transform: translate(30px, 30px) scale(1.1); }
        }

        .login-card {
            background: rgba(255,255,255,0.05);
            backdrop-filter: blur(20px);
            -webkit-backdrop-filter: blur(20px);
            border: 1px solid rgba(255,255,255,0.1);
            border-radius: 20px;
            padding: 2.5rem 2rem;
            width: 100%;
            max-width: 420px;
            box-shadow: 0 8px 40px rgba(0,0,0,0.4);
            position: relative;
            z-index: 10;
        }
        .brand-icon {
            width: 64px; height: 64px;
            background: linear-gradient(135deg, var(--em-blue), var(--em-teal));
            border-radius: 16px;
            display: flex; align-items: center; justify-content: center;
            margin: 0 auto 1rem;
            font-size: 2rem;
            box-shadow: 0 4px 20px rgba(13,110,253,0.4);
        }
        .form-control {
            background: rgba(255,255,255,0.08);
            border: 1px solid rgba(255,255,255,0.15);
            color: #fff !important;
            border-radius: 10px;
            padding: .65rem 1rem;
            transition: border-color .2s, box-shadow .2s;
        }
        .form-control:focus {
            background: rgba(255,255,255,0.12);
            border-color: var(--em-blue);
            box-shadow: 0 0 0 3px rgba(13,110,253,0.25);
            color: #fff;
        }
        .form-control::placeholder { color: rgba(255,255,255,0.35); }
        .form-label { color: rgba(255,255,255,0.75); font-size: .875rem; font-weight: 500; }

        .btn-login {
            background: linear-gradient(135deg, var(--em-blue), #0a58ca);
            border: none;
            border-radius: 10px;
            padding: .7rem;
            font-weight: 600;
            font-size: 1rem;
            letter-spacing: .5px;
            transition: transform .15s, box-shadow .15s;
            box-shadow: 0 4px 15px rgba(13,110,253,0.4);
        }
        .btn-login:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 20px rgba(13,110,253,0.5);
        }

        .input-group-text {
            background: rgba(255,255,255,0.08);
            border: 1px solid rgba(255,255,255,0.15);
            color: rgba(255,255,255,0.5);
            border-right: none;
        }
        .input-group .form-control { border-left: none; }

        .toggle-pw {
            background: rgba(255,255,255,0.08);
            border: 1px solid rgba(255,255,255,0.15);
            border-left: none;
            color: rgba(255,255,255,0.5);
            cursor: pointer;
            border-radius: 0 10px 10px 0;
            padding: .65rem .85rem;
            transition: color .2s;
        }
        .toggle-pw:hover { color: var(--em-teal); }

        h2 { color: #fff; font-weight: 700; }
        p.subtitle { color: rgba(255,255,255,0.5); font-size: .875rem; }
        .powered-by { color: rgba(255,255,255,0.3); font-size: .75rem; }
    </style>
</head>
<body>

<div class="login-card">

    <!-- Brand icon -->
    <div class="brand-icon">
        <i class="bi bi-droplet-fill text-white"></i>
    </div>

    <!-- Heading -->
    <h2 class="text-center mb-1">eMilk ATM System</h2>
    <p class="subtitle text-center mb-4">Sign in to your account to continue</p>

    <!-- Logout success message -->
    <c:if test="${param.logout == 'true'}">
        <div class="alert alert-success py-2 small text-center">
            <i class="bi bi-check-circle me-1"></i> You have been logged out successfully.
        </div>
    </c:if>

    <!-- Error message -->
    <c:if test="${not empty error}">
        <div class="alert alert-danger py-2 small text-center">
            <i class="bi bi-exclamation-triangle me-1"></i>
            <c:out value="${error}"/>
        </div>
    </c:if>

    <!-- Login Form -->
    <form action="${pageContext.request.contextPath}/login" method="post" id="loginForm">

        <!-- Email -->
        <div class="mb-3">
            <label class="form-label" for="email">Email Address</label>
            <div class="input-group">
                <span class="input-group-text"><i class="bi bi-envelope"></i></span>
                <input type="email" id="email" name="email" class="form-control"
                       placeholder="admin@emilk.com" required autofocus
                       value="<c:out value='${param.email}'/>"/>
            </div>
        </div>

        <!-- Password -->
        <div class="mb-4">
            <label class="form-label" for="password">Password</label>
            <div class="input-group">
                <span class="input-group-text"><i class="bi bi-lock"></i></span>
                <input type="password" id="password" name="password" class="form-control"
                       placeholder="••••••••" required/>
                <button type="button" class="toggle-pw" id="togglePw" title="Show/Hide password">
                    <i class="bi bi-eye" id="toggleIcon"></i>
                </button>
            </div>
        </div>

        <!-- Submit -->
        <button type="submit" class="btn btn-primary btn-login w-100">
            <i class="bi bi-box-arrow-in-right me-2"></i> Sign In
        </button>
    </form>

    <hr class="my-4" style="border-color:rgba(255,255,255,0.1)"/>
    <p class="powered-by text-center">
        Powered by <strong class="text-info">IDMC Technologies</strong> &mdash; eMilk ATM Platform
    </p>
</div>

<script>
    // Toggle password visibility
    document.getElementById('togglePw').addEventListener('click', function () {
        const pw = document.getElementById('password');
        const icon = document.getElementById('toggleIcon');
        if (pw.type === 'password') {
            pw.type = 'text';
            icon.className = 'bi bi-eye-slash';
        } else {
            pw.type = 'password';
            icon.className = 'bi bi-eye';
        }
    });
</script>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
