<%@ Page Language="C#" AutoEventWireup="true" CodeFile="Login.aspx.cs" Inherits="Login" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head id="Head1" runat="server">
    <title>EnergyCommand | Secure Login</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700&display=swap"
        rel="stylesheet" />
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <style>

        :root {
            --primary:#022b4f;
            --accent:#22c55e;
        }

        * {
            margin:0;
            padding:0;
            box-sizing:border-box;
            font-family:'Outfit',sans-serif;
        }

        body {
            min-height:100vh;
            display:flex;
            flex-direction:column;
            background: #ffff;
            background-size:400% 400%;
            animation:bgMove 12s ease infinite;
        }

        @keyframes bgMove {
            0%{background-position:0% 50%;}
            50%{background-position:100% 50%;}
            100%{background-position:0% 50%;}
        }

        /* ================= HEADER FIXED ================= */
        .header {
            position:fixed;
            top:0;
            left:0;
            width:100%;
            height:60px;
            display:flex;
            justify-content:space-between;
            align-items:center;
            padding:0 40px;
            color:white;
            background: linear-gradient(180deg, #022b4f, #02457A);
            backdrop-filter: blur(12px);
            z-index:1000;
        }

        .logo {
            font-size:22px;
            font-weight:800;
        }

        .logo span {
            color:var(--accent);
        }

        /* ================= FOOTER FIXED ================= */
        .footer {
            position:fixed;
            bottom:0;
            left:0;
            width:100%;
            display:flex;
            justify-content:space-between;
            padding:12px 40px;
            color:white;
            font-size:12px;
            background: linear-gradient(180deg, #022b4f, #02457A);
            backdrop-filter: blur(12px);
            z-index:1000;
        }

        /* ================= MAIN ================= */
        .main {
            flex:1;
            display:flex;
            align-items:center;
            justify-content:center;
            padding:200px 20px 80px 20px; /* space for header/footer */
        }

        /* ================= CARD ================= */
        .card {
            width:1000px;
            display:flex;
            border-radius:24px;
            overflow:hidden;
            background:white;
            box-shadow:0 25px 70px rgba(0,0,0,0.35);
        }

        .left {
            flex:1;
            background:linear-gradient(180deg,#022b4f,#02457A);
            color:white;
            display:flex;
            flex-direction:column;
            align-items:center;
            justify-content:center;
            padding:40px;
            text-align:center;
        }

        .left h1 { font-size:42px; margin-top:15px; }
        .left p { font-size:14px; opacity:0.85; margin-top:10px; max-width:320px; line-height:1.6; }

        .right {
            flex:1;
            padding:60px;
        }

        .right h2 {
            font-size:30px;
            color:var(--primary);
        }

        .sub {
            font-size:14px;
            color:#64748b;
            margin-bottom:25px;
        }

        .input {
            width:100%;
            padding:14px;
            margin:10px 0;
            border-radius:12px;
            border:1px solid #e2e8f0;
            background:#f8fafc;
            outline:none;
        }

        .input:focus {
            border-color:#0A6EBD;
            box-shadow:0 0 0 4px rgba(2,69,122,0.12);
            background:white;
        }

        .btn {
            width:100%;
            padding:15px;
            margin-top:10px;
            border:none;
            border-radius:12px;
            background:linear-gradient(135deg,#02457A,#0A6EBD);
            color:white;
            font-weight:700;
            cursor:pointer;
            text-transform:uppercase;
        }

        .security {
            margin-top:18px;
            padding:14px;
            background:#f1f5f9;
            border-radius:12px;
            font-size:12px;
            color:#64748b;
        }
        @media (max-width:900px) {
            .card {
                flex-direction:column;
                width:95%;
            }

            .right {
                padding:40px;
            }

            .footer {
                flex-direction:column;
                text-align:center;
                gap:6px;
            }
        }

    </style>
</head>
<body>
    <form id="form1" runat="server">
    <!-- HEADER -->
    <div class="header">
        <div class="logo">
            Energy Monitoring System<span> </span>
        </div>
        <div>
        </div>
    </div>
    <!-- MAIN -->
    <div class="main">
        <div class="card">
            <!-- LEFT -->
            <div class="left">
                <img src="EMSImages/EMSLoGO.PNG" style="width: 90px; height: 90px; background: #fff;
                    border-radius: 42px;" />
                <h1>
                    Energy Monitoring System</h1>
                <p>
                    Real-Time Energy Intelligence & Enterprise Control System</p>
            </div>
            <!-- RIGHT -->
            <div class="right">
                <h2>
                    Welcome Back</h2>
                <div class="sub">
                    Sign in to access your dashboard securely</div>
                <asp:TextBox ID="txtUserName" runat="server" CssClass="input" placeholder="Username" />
                <asp:TextBox ID="txtPassWord" runat="server" CssClass="input" TextMode="Password"
                    placeholder="Password" />
                <asp:Button ID="btnLogin" runat="server" Text="Login" CssClass="btn" OnClick="btnLogin_Click" />
                <div class="security">
                    🔒 Authorized access only. All login attempts are monitored and encrypted.
                </div>
            </div>
        </div>
    </div>
    <!-- FOOTER -->
    <div class="footer">
        <div>
            © 2026 Energy Monitoring System | Designed By Thought Bliss Solutions</div>
        <div>
            </div>
    </div>
    </form>
</body>
</html>
