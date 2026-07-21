<%@ Page Title="" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="PowerQuality.aspx.cs" Inherits="PowerQuality" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="Server">
    <style>
    /* 1. Dashboard Grid Layout */
    .dashboard-grid {
        display: grid;
        grid-template-columns: repeat(7, 1fr);
        gap: 15px;
        margin-bottom: 30px;
        width: 100%;
    }

    /* 2. Base Card Styling */
    .data-card {
        background: #ffffff;
        border-radius: 8px;
        padding: 20px;
        display: flex;
        align-items: flex-start;
        gap: 15px;
        /* Default soft shadow */
        box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -1px rgba(0, 0, 0, 0.06);
        transition: transform 0.3s ease, box-shadow 0.3s ease;
        cursor: pointer;
    }

    /* 3. Hover Interaction (Zoom + Enhanced Shadow) */
    .data-card:hover {
        transform: scale(1.05);
        /* Enhanced depth shadow on hover */
        box-shadow: 0 20px 25px -5px rgba(0, 0, 0, 0.15), 0 10px 10px -5px rgba(0, 0, 0, 0.04);
        z-index: 10;
    }

    /* 4. Icon Box */
    .card-icon {
        width: 40px;
        height: 40px;
        border-radius: 6px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 18px;
        color: #ffffff;
    }

    /* 5. Text Styling */
    .card-info { flex-grow: 1; }
    
    .card-label { 
        font-size: 11px; 
        text-transform: uppercase; 
        color: #012778fa; 
        font-weight: 700; 
        margin-bottom: 4px; 
    }
    
    .card-value { 
        font-size: 22px; 
        font-weight: 800; 
        color: #012778fa; 
        margin-bottom: 2px; 
    }

    /* 6. Theme Accents (Background & Icon Colors) */
    /* Green Theme */
    .theme-green { background-color: #ecfdf5; }
    .theme-green .card-icon { background-color: #10b981; }

    /* Blue Theme */
    .theme-blue { background-color: #eff6ff; }
    .theme-blue .card-icon { background-color: #2563eb; }

    /* Yellow Theme */
    .theme-yellow { background-color: #fff9e6; }
    .theme-yellow .card-icon { background-color: #ffc107; }

    /* Red Theme */
    .theme-red { background-color: #fef2f2; }
    .theme-red .card-icon { background-color: #ef4444; }
    
      .select
        {
            padding: 8px 12px;
            border: 1px solid #d1d5db;
            border-radius: 6px;
            font-size: 14px;
            color: #374151;
        }
</style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-content">
        <div class="page active" id="page-power">
            <div class="page-header"><div><h1 class="page-title">Energy Cost Analytics</h1><p class="page-subtitle">Cost breakdown &amp; optimization</p></div>
            <div class="card-actions d-flex align-items-center gap-2">
                    <asp:DropDownList ID="ddlWeek" class="select" runat="server">
                        <asp:ListItem Text="Week" Value="Current"></asp:ListItem>
                        <asp:ListItem Text="Month" Value="1"></asp:ListItem>
                    </asp:DropDownList>
                    <asp:DropDownList ID="ddlMachine" class="select" runat="server">
                    </asp:DropDownList>
                </div>
            
            </div>
            <div class="dashboard-grid">
                <div class="data-card theme-green">
                    <div class="card-icon">
                        <i class="fa fa-bolt"></i>
                    </div>
                    <div class="card-info">
                        <div class="card-label">
                            Voltage (V)</div>
                        <div class="card-value" id="lblVoltage">
                            0</div>
                    </div>
                </div>
                <div class="data-card theme-blue">
                    <div class="card-icon">
                        <i class="fa fa-microchip"></i>
                    </div>
                    <div class="card-info">
                        <div class="card-label">
                            Current (A)</div>
                        <div class="card-value" id="lblCurrent">
                            0</div>
                    </div>
                </div>
                <div class="data-card theme-yellow">
                    <div class="card-icon">
                        <i class="fa fa-wave-square"></i>
                    </div>
                    <div class="card-info">
                        <div class="card-label">
                            Frequency (Hz)</div>
                        <div class="card-value" id="lblFrequency">
                            0</div>
                    </div>
                </div>
                <div class="data-card theme-red">
                    <div class="card-icon">
                        <i class="fa fa-cog"></i>
                    </div>
                    <div class="card-info">
                        <div class="card-label">
                            Power Factor</div>
                        <div class="card-value" id="lblPowerFactor">
                            0</div>
                    </div>
                </div>
                <div class="data-card theme-green">
                    <div class="card-icon">
                        <i class="fa fa-battery-full"></i>
                    </div>
                    <div class="card-info">
                        <div class="card-label">
                            Active kW</div>
                        <div class="card-value" id="lblActiveKW">
                            0</div>
                    </div>
                </div>
                <div class="data-card theme-blue">
                    <div class="card-icon">
                        <i class="fa fa-balance-scale"></i>
                    </div>
                    <div class="card-info">
                        <div class="card-label">
                            kVAR</div>
                        <div class="card-value" id="lblKVAR">
                            0</div>
                    </div>
                </div>
                <div class="data-card theme-yellow">
                    <div class="card-icon">
                        <i class="fa fa-chart-line"></i>
                    </div>
                    <div class="card-info">
                        <div class="card-label">
                            kVA</div>
                        <div class="card-value" id="lblKVA">
                            0</div>
                    </div>
                </div>
            </div>
            <div class="cards-grid">
                <div class="card span-2">
                    <div class="card-header">
                        <div>
                            <div class="card-title">
                                Voltage Waveform</div>
                            <div class="card-subtitle">
                                Three-phase voltage</div>
                        </div>
                    </div>
                    <div class="chart-container">
                        <canvas id="voltageChart" height="350"></canvas>
                    </div>
                </div>
                <div class="card span-2">
                    <div class="card-header">
                        <div>
                            <div class="card-title">
                                Voltage Waveform</div>
                            <div class="card-subtitle">
                                Three-phase voltage</div>
                        </div>
                    </div>
                    <div class="chart-container">
                        <canvas id="pfChart" height="350"></canvas>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContaintEndassett" runat="server">
    <script src="assets/js/LoadPowerQualityDashboard_init.js" type="text/javascript"></script>
    <script type="text/javascript">
        $(document).ready(function () {
            LoadPowerQualityDashboard.init(1);
        });
    </script>
</asp:Content>
