<%@ Page Title="" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="ShiftEfficiency.aspx.cs" Inherits="ShiftEfficiency" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="Server">
    <style type="text/css">
        .status-on
        {
            background: #DCFCE7;
            color: #15803D;
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }
        .status-off
        {
            background: #FEE2E2;
            color: #B91C1C;
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }
        
        .status-pill.fault
        {
            background: var(--danger-soft);
            color: var(--danger);
        }
        
        .page-content
        {
            padding: 20px;
        }
        
        .page-header
        {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 24px;
            flex-wrap: wrap;
            gap: 15px;
        }
        
        
        .card-actions
        {
            display: flex;
            gap: 10px;
        }
        
        .card-btn
        {
            border: none;
            background: #f3f4f6;
            color: #012778fa;
            padding: 10px 18px;
            border-radius: 10px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .card-btn:hover
        {
            background: #2563eb;
            color: #fff;
        }
        
        .cards-grid
        {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
            gap: 20px;
            margin-bottom: 7px;
        }
        
        .card
        {
            position: relative;
            background: #ffffff;
            border-radius: 18px;
            padding: 15px;
            box-shadow: 0 4px 18px rgba(0,0,0,0.06);
            border: 1px solid #f1f5f9;
            overflow: hidden;
            transition: all 0.3s ease;
        }
        
        .card:hover
        {
            transform: translateY(-4px);
            box-shadow: 0 10px 28px rgba(0,0,0,0.10);
        }
        
        .card-header
        {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 14px;
        }
        
        
        
        .kpi-icon
        {
            position: absolute;
            top: 20px;
            right: 20px;
            width: 48px;
            height: 48px;
            border-radius: 14px;
            background: linear-gradient(135deg, #2563eb, #3b82f6);
            display: flex;
            align-items: center;
            justify-content: center;
            color: #fff;
            font-size: 20px;
            box-shadow: 0 6px 18px rgba(37,99,235,0.25);
        }
        
        .kpi-value
        {
            display: flex;
            flex-direction: column;
            gap: 6px;
            margin-top: 18px;
        }
        
        .energy-value
        {
            font-size: 22px;
            font-weight: bold;
            color: #012778fa;
            line-height: 1;
        }
        
        .cost-value
        {
            font-size: 16px;
            font-weight: 600;
            color: #10b981;
        }
        
        .kpi-label
        {
            margin-top: 16px;
            font-size: 14px;
            color: #012778fa;
            font-weight: 500;
        }
        
        #highestConsumerCard
        {
            background: linear-gradient(135deg,var(--primary-blue),var(--deep-blue));
        }
        
        #highestConsumerCard .card-title, #highestConsumerCard .kpi-value, #highestConsumerCard .kpi-label
        {
            color: #ffffff;
        }
        
        #highestConsumerCard .kpi-icon
        {
            background: linear-gradient(135deg, #10b981, #34d399);
        }
        
        .chart-card
        {
            padding: 24px;
        }
        
        
        
        .chart-container
        {
            position: relative;
            width: 100%;
            height: 550px !important;
        }
        
        
        
        @media (max-width: 768px)
        {
            .page-header
            {
                flex-direction: column;
                align-items: flex-start;
            }
        
            .card-title
            {
                font-size: 24px;
            }
        
            .energy-value
            {
                font-size: 24px;
            }
        
            .chart-container
            {
                height: 320px;
            }
        }
        .dt-icon-btn
        {
            width: 18px;
            height: 18px;
        }
        /* =========================
   PRINT
========================== */
        
        .print-body
        {
            font-size: 11px;
            font-family: 'Segoe UI' ,sans-serif;
            padding: 8px;
            margin: 0;
            color: #0f172a;
        }
        
        .print-header
        {
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 2px solid #0f172a;
            padding-bottom: 8px;
            margin-bottom: 10px;
        }
        
        .print-header-left
        {
            display: flex;
            align-items: center;
            gap: 12px;
        }
        
        .print-logo
        {
            height: 60px;
            width: auto;
        }
        
        .print-title
        {
            font-size: 24px;
            font-weight: 700;
            color: #0f172a;
            line-height: 28px;
        }
        
        .print-subtitle
        {
            color: #64748b;
            font-size: 13px;
            margin-top: 3px;
        }
        
        .print-date-block
        {
            text-align: right;
            font-size: 11px;
            color: #334155;
            line-height: 18px;
        }
        
        .print-table
        {
            font-size: 11px !important;
            width: 100% !important;
            border-collapse: collapse !important;
            margin-top: 5px !important;
        }
        
        .print-table thead th
        {
            background: #0f172a !important;
            color: #ffffff !important;
            padding: 8px 6px !important;
            border: 1px solid #cbd5e1 !important;
            font-weight: 600 !important;
            text-align: left !important;
        }
        
        .print-table tbody td
        {
            padding: 6px !important;
            border: 1px solid #e2e8f0 !important;
            color: #1e293b !important;
        }
        
        .print-table tbody tr:nth-child(odd)
        {
            background: #f8fafc !important;
        }
        
        .print-footer
        {
            margin-top: 12px;
            text-align: center;
            font-size: 10px;
            color: #64748b;
            border-top: 1px solid #cbd5e1;
            padding-top: 6px;
        }
        .filter-bar
        {
            display: flex;
            align-items: center;
            gap: 12px;
            background: #ffffff;
            padding: 15px 20px;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
            border: 1px solid #e5e7eb;
        }
        .select, .date-control
        {
            padding: 8px 12px;
            border: 1px solid #d1d5db;
            border-radius: 6px;
            font-size: 14px;
            color: #374151;
        }
        .alert-btn
        {
            background: #ffffff !important;
            border: 1px solid #dbe2ea !important;
            border-radius: 10px !important;
            padding: 8px 12px !important;
            margin-right: 6px !important;
            transition: 0.3s;
            box-shadow: 0 2px 5px rgba(0,0,0,0.05);
        }
        
        .alert-btn:hover
        {
            transform: translateY(-2px);
            box-shadow: 0 6px 14px rgba(0,0,0,0.10);
        }
        
        .alert-btn img
        {
            display: block;
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="Server">
    <div class="page-content">
        <div class="page active" id="page-shift">
            <!-- HEADER -->
            <div class="page-header">
                <div>
                    <div class="card-title">
                        Shift Efficiency
                    </div>
                    <div class="card-subtitle">
                        Energy consumption analysis by production shifts
                    </div>
                </div>
                <div class="card-actions d-flex align-items-center gap-2">
                    <asp:DropDownList ID="ddlWeek" class="select" runat="server">
                        <asp:ListItem Text="Week" Value="Current"></asp:ListItem>
                        <asp:ListItem Text="Month" Value="1"></asp:ListItem>
                    </asp:DropDownList>
                    <asp:DropDownList ID="ddlMachine" class="select" runat="server">
                    </asp:DropDownList>
                </div>
            </div>
            <!-- KPI CARDS -->
            <div class="cards-grid">
                <!-- SHIFT A -->
                <div class="card">
                    <div class="kpi-icon">
                        <i class="fa-solid fa-sun"></i>
                    </div>
                    <div class="card-header">
                        <div class="card-title">
                            Shift A (06:00–14:00)
                        </div>
                    </div>
                    <div class="kpi-value mono">
                        <span class="energy-value" id="morningEnergy">0 kWh</span> <span class="cost-value"
                            id="morningCost">₹0</span>
                    </div>
                    <div class="kpi-label" id="morningAvg">
                        Avg: 0 kWh/hr
                    </div>
                </div>
                <!-- SHIFT B -->
                <div class="card">
                    <div class="kpi-icon">
                        <i class="fa-solid fa-cloud-sun"></i>
                    </div>
                    <div class="card-header">
                        <div class="card-title">
                            Shift B (14:00–22:00)
                        </div>
                    </div>
                    <div class="kpi-value mono">
                        <span class="energy-value" id="afternoonEnergy">0 kWh</span> <span class="cost-value"
                            id="afternoonCost">₹0</span>
                    </div>
                    <div class="kpi-label" id="afternoonAvg">
                        Avg: 0 kWh/hr
                    </div>
                </div>
                <!-- SHIFT C -->
                <div class="card">
                    <div class="kpi-icon">
                        <i class="fa-solid fa-moon"></i>
                    </div>
                    <div class="card-header">
                        <div class="card-title">
                            Shift C (22:00–06:00)
                        </div>
                    </div>
                    <div class="kpi-value mono">
                        <span class="energy-value" id="nightEnergy">0 kWh</span> <span class="cost-value"
                            id="nightCost">₹0</span>
                    </div>
                    <div class="kpi-label" id="nightAvg">
                        Avg: 0 kWh/hr
                    </div>
                </div>
                <!-- HIGHEST CONSUMER -->
                <div class="card" id="highestConsumerCard">
                    <div class="kpi-icon">
                        <i class="fa-solid fa-bolt"></i>
                    </div>
                    <div class="card-header">
                        <div class="card-title">
                            Highest Consumer
                        </div>
                    </div>
                    <div class="kpi-value mono" style="font-size: 20px;">
                        <span id="highestConsumerName">--</span>
                    </div>
                    <div class="kpi-label" id="highestConsumerValue" style="font-size: 18px; font-weight: 700;
                        color: #34d399;">
                        0 kWh
                    </div>
                </div>
            </div>
            <div class="cards-grid">
                <div class="card span-2">
                    <div class="card-header">
                        <div>
                            <div class="card-title">
                                Shift-wise Energy Trend</div>
                            <div class="card-subtitle">
                                Last 7 days comparison</div>
                        </div>
                    </div>
                    <div class="chart-container">
                        <canvas id="shiftChart" style="width: 100%;"></canvas>
                    </div>
                </div>
                <div class="card span-2">
                    <div class="card-header">
                        <div class="card-title">
                            Shift Distribution Today
                        </div>
                        <div class="card-subtitle">
                        </div>
                    </div>
                    <div id="chartContainer" style="width: 100%; height: 300px;">
                        <canvas id="ShiftDistributionToday" style="width: 100%; height: 300px;"></canvas>
                    </div>
                    <div class="gauge-label">
                    </div>
                </div>
            </div>
            <div class="cards-grid">
                <div class="card chart-card">
                    <div class="card-title" style="margin-bottom: 16px;">
                        Machine-wise Shift Consumption — Today
                    </div>
                    <div class="chart-container">
                        <table class="data-table" id="tblMachineShiftConsumption">
                            <thead>
                                <tr>
                                    <th>
                                        Machine ID
                                    </th>
                                    <th>
                                        Type
                                    </th>
                                    <th>
                                        Shift A (kWh)
                                    </th>
                                    <th>
                                        Shift B (kWh)
                                    </th>
                                    <th>
                                        Shift C (kWh)
                                    </th>
                                    <th>
                                        Total
                                    </th>
                                    <th>
                                        Status
                                    </th>
                                </tr>
                            </thead>
                            <tbody>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContaintEndassett" runat="Server">
    <script src="assets/js/ShiftEnergyChart_init.js" type="text/javascript"></script>
    <script type="text/javascript">

        $(document).ready(function () {

            ShiftEnergyDashboard.init(1);

        });

    </script>
</asp:Content>
