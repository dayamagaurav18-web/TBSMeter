<%@ Page Title="BTU & Thermal Energy Dashboard" Language="C#" MasterPageFile="~/Site.master"
    AutoEventWireup="true" CodeFile="BTUThermalEnergy.aspx.cs" Inherits="BTUThermalEnergy" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="Server">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" />
    <style>
        
        .heat-green{
     background: var(--card-bg);
    border: 1px solid var(--border-color);
}

.heat-blue{
    background: var(--card-bg);
    border: 1px solid var(--border-color);
}


        /* =====================================================
            KPI GRID
        ===================================================== */
        .cards-grid
        {
            display: grid;
            grid-template-columns: repeat(5, 1fr);
            gap: 16px;
            margin-bottom: 8px;
        }
        
        /* Remove 'background' and 'border' from .kpi-card here */
        .kpi-card
        {
            border-radius: 22px;
            padding: 15px; /* Reduced padding for a more compact look */
            position: relative;
            overflow: hidden;
            min-height: 120px; /* Reduced height from 170px to 120px */
            transition: all .25s ease;
            box-shadow: 0 12px 35px rgba(15,23,42,.06), 0 3px 10px rgba(15,23,42,.04);
        }
        /* Specific background classes as we discussed */
        /* Blue Cards (Real-Time Demand, Monthly Consumption) */
.kpi-card-blue {
    background: linear-gradient(135deg, #e3f0ff, #d1e7ff);
    border: 1px solid #aaccff;
    color: #004a99;
}

/* Green Cards (Today's Consumption, Power Factor, CO2 Reduction) */
.kpi-card-green {
    background: linear-gradient(135deg, #e0f9e9, #c8f5d7);
    border: 1px solid #82e0aa;
    color: #006825;
}

/* Orange/Red Card (Peak Demand) */
.kpi-card-orange {
    background: linear-gradient(135deg, #fff2e0, #ffe5cc);
    border: 1px solid #ffcc99;
    color: #cc5500;
}
        
        .kpi-card:hover
        {
            transform: translateY(-4px);
        }
        .kpi-card:before
        {
            content: "";
            top: -60px;
            right: -60px;
            width: 160px;
            height: 160px;
            border-radius: 50%;
            background: rgba(255,255,255,.6);
        }
        
        .kpi-icon
        {
            width: 36px; /* Slightly smaller icon container */
            height: 36px;
            border-radius: 12px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 12px; /* Reduced space below icon */
            font-size: 14px;
        }
        .kpi-value
        {
            font-size: 24px; /* Reduced font size for smaller height */
            font-weight: 800;
            color: #012778fa;
            line-height: 1;
            margin-bottom: 8px;
            letter-spacing: -1px;
        }
        
        .kpi-orange
        {
            background: #d97706;
            color: #fff;
        }
        .kpi-blue
        {
            background: #0284c7;
            color: #fff;
        }
        .kpi-green
        {
            background: #059669;
            color: #fff;
        }
        
        .kpi-value
        {
            font-size: 23px;
            font-weight: 600;
            color: #012778fa;
            line-height: 1;
            margin-bottom: 12px;
            letter-spacing: -1px;
        }
        .kpi-value span
        {
            font-size: 16px;
            font-weight: 600;
            margin-left: 4px;
            color: #012778;
        }
        .kpi-label
        {
            font-size: 12px;
            color: #012778;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1px;
        }
        
        /* =====================================================
            COMMON CARD & HEATMAP
        ===================================================== */
        .dashboard-card
        {
            background: linear-gradient(145deg, #ffffff, #f8fafc);
            border: 1px solid #e2e8f0;
            border-radius: 22px;
            padding: 24px;
            box-shadow: 0 12px 35px rgba(15,23,42,.05);
            margin-bottom: 5px;
        }
        .card-header
        {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding-bottom: 16px;
            margin-bottom: 20px;
            border-bottom: 1px dashed #dbe4ef;
        }
       
        .card-title-icon
        {
            width: 32px;
            height: 32px;
            border-radius: 10px;
            background: #f1f5f9;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #475569;
        }
        .live-badge
        {
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: .7px;
            color: #94a3b8;
        }
        
        .heatmap-grid
        {
            display: flex;
            gap: 16px;
            flex-wrap: wrap;
        }
        .heatmap-block
        {
            flex: 1;
            min-width: 280px;
            max-width: 340px;
            padding: 18px;
            border-radius: 20px;
            border: 1px solid var(--border-color);
            transition: all .25s ease;
        }
        .heatmap-block:hover
        {
            transform: translateY(-4px);
        }
        .heat-red
        {
            background: var(--card-bg);
                 border: 1px solid var(--border-color);
        }
        .heat-orange
        {
            background: var(--card-bg);
                 border: 1px solid var(--border-color);
        }
        
        .block-top
        {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 16px;
        }
        .block-name
        {
            font-size: 13px;
            font-weight: 800;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: #012778fa;
        }
        .status-pill
        {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            padding: 4px 10px;
            border-radius: 30px;
            font-size: 10px;
            font-weight: 800;
        }
        .status-pill.red
        {
            background: #fef2f2;
            color: #dc2626;
        }
        .status-pill.orange
        {
            background: #fff7ed;
            color: #ea580c;
        }
        .dot
        {
            width: 6px;
            height: 6px;
            border-radius: 50%;
            background: currentColor;
        }
        
        .heat-value
        {
            font-size: 27px;
            font-weight: 600;
            color: #012778fa;
            line-height: 1;
            letter-spacing: -1px;
            margin-bottom: 18px;
        }
        .heat-value span
        {
            font-size: 16px;
            color: #012778fa;
            font-weight: 700;
        }
        .heat-footer
        {
            display: flex;
            gap: 10px;
            padding-top: 14px;
            border-top: 1px solid var(--border-color);
            flex-wrap: wrap;
        }
        .metric-pill
        {
            padding: 7px 10px;
            border-radius: 10px;
            font-size: 12px;
            font-weight: 700;
        }
        .metric-temp
        {
            background: rgba(255,255,255,.65);
            color: #dc2626;
        }
        .metric-flow
        {
            background: rgba(255,255,255,.65);
            color:#012778;
        }
        
        /* =====================================================
            CHARTS & TABLES
        ===================================================== */
        .dashboard-row
        {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 18px;
            margin-bottom: 5px;
        }
        .chart-wrapper
        {
            height: 260px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }
        .chart-body
        {
            flex: 1;
            display: flex;
            align-items: flex-end;
            justify-content: space-around;
            position: relative;
            border-bottom: 2px solid #dbe4ef;
            padding-bottom: 10px;
        }
        .grid-line
        {
            position: absolute;
            width: 100%;
            border-top: 1px dashed #e2e8f0;
        }
        .grid-1
        {
            top: 0;
        }
        .grid-2
        {
            top: 25%;
        }
        .grid-3
        {
            top: 50%;
        }
        .grid-4
        {
            top: 75%;
        }
        .bar-group
        {
            width: 50px;
            display: flex;
            flex-direction: column;
            align-items: center;
            z-index: 1;
        }
        .bar
        {
            width: 24px;
            border-radius: 10px 10px 0 0;
            background: linear-gradient(180deg,#f59e0b,#d97706);
            box-shadow: 0 10px 20px rgba(245,158,11,.20);
            transition: all .25s ease;
        }
        .bar:hover
        {
            transform: scaleY(1.04);
        }
        .bar1
        {
            height: 150px;
        }
        .bar2
        {
            height: 105px;
        }
        .bar3
        {
            height: 72px;
        }
        .bar4
        {
            height: 44px;
        }
        .bar5
        {
            height: 32px;
        }
        .bar6
        {
            height: 120px;
        }
        .x-axis
        {
            display: flex;
            justify-content: space-around;
            margin-top: 14px;
        }
        .x-axis span
        {
            width: 50px;
            text-align: center;
            font-size: 12px;
            font-weight: 700;
            color: #012778fa;
        }
        
        .legend
        {
            display: flex;
            justify-content: flex-end;
            gap: 16px;
            margin-bottom: 20px;
        }
        .legend-item
        {
            display: flex;
            align-items: center;
            gap: 6px;
            font-size: 12px;
            color: #012778fa;
            font-weight: 700;
        }
        .legend-dot
        {
            width: 9px;
            height: 9px;
            border-radius: 50%;
        }
        .blue
        {
            background: #2563eb;
            color:#fff;
        }
        .green
        {
            background: #10b981;
            color:#fff;
        }
        .summary-box
        {
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 16px;
            padding: 18px;
        }
        .summary-head, .summary-row
        {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .summary-head
        {
            padding-bottom: 12px;
            margin-bottom: 12px;
            border-bottom: 1px solid #e2e8f0;
        }
        .summary-head span
        {
            font-size: 11px;
            font-weight: 800;
            color: #012778fa;
            text-transform: uppercase;
            letter-spacing: .7px;
        }
        .summary-row
        {
            padding: 10px 0;
            font-size: 13px;
            color: #012778;
            font-weight: 600;
        }
        .success-text
        {
            color: #059669;
            font-weight: 800;
        }
        .info-text
        {
            color: #2563eb;
            font-weight: 800;
        }
        
        .mono
        {
            
        }
        .delta-green
        {
            color: #059669 !important;
            font-weight: 800 !important;
        }
        .badge-success
        {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 12px;
            border-radius: 30px;
            background: #dcfce7;
            color: #166534;
            font-size: 12px;
            font-weight: 700;
        }
        .badge-success .dot
        {
            background: #16a34a;
        }
        
        @media (max-width:1200px)
        {
            .dashboard-row
            {
                grid-template-columns: 1fr;
            }
        }
        @media (max-width:992px)
        {
            .cards-grid
            {
                grid-template-columns: repeat(2,1fr);
            }
        }
        @media (max-width:768px)
        {
            .cards-grid
            {
                grid-template-columns: 1fr;
            }
            .page-title
            {
                font-size: 28px;
            }
            .kpi-card
            {
                min-height: auto;
            }
            .kpi-value, .heat-value
            {
                font-size: 36px;
            }
            .dashboard-card
            {
                padding: 18px;
            }
        }
    </style>
    <style>
        /* Grid Lines */
        .grid-line
        {
            position: absolute;
            left: 0;
            width: 100%;
            height: 1px;
            background: rgba(255,255,255,0.08);
        }
        
        .grid-1
        {
            top: 20%;
        }
        .grid-2
        {
            top: 40%;
        }
        .grid-3
        {
            top: 60%;
        }
        .grid-4
        {
            top: 80%;
        }
        
        /* SVG Chart */
        .line-chart
        {
            position: absolute;
            width: 100%;
            height: 100%;
            z-index: 2;
        }
        
        /* Filled Area */
        .area-path
        {
            fill: url(#lineGradient);
        }
        
        /* Line */
        .line-path
        {
            fill: none;
            stroke: #ff7b00;
            stroke-width: 4;
            stroke-linecap: round;
            stroke-linejoin: round;
            filter: drop-shadow(0 0 8px rgba(255,123,0,0.45));
        }
        
        /* Dots */
        .line-chart circle
        {
            fill: #ff7b00;
            stroke: #fff;
            stroke-width: 3;
            transition: 0.3s ease;
        }
        
        .line-chart circle:hover
        {
            r: 9;
            fill: #fff;
            stroke: #ff7b00;
        }
        
        
          .dt-icon-btn{
    width:18px;
    height:18px;
}
/* =========================
   PRINT
========================== */

.print-body{
    font-size:11px;
    font-family:'Segoe UI',sans-serif;
    padding:8px;
    margin:0;
    color:#012778fa;
}

.print-header{
    display:flex;
    justify-content:space-between;
    align-items:center;
    border-bottom:2px solid #012778fa;
    padding-bottom:8px;
    margin-bottom:10px;
}

.print-header-left{
    display:flex;
    align-items:center;
    gap:12px;
}

.print-logo{
    height:60px;
    width:auto;
}

.print-title{
    font-size:24px;
    font-weight:700;
    color:#012778fa;
    line-height:28px;
}

.print-subtitle{
    color:#012778fa;
    font-size:13px;
    margin-top:3px;
}

.print-date-block{
    text-align:right;
    font-size:11px;
    color:#334155;
    line-height:18px;
}

.print-table{
    font-size:11px !important;
    width:100% !important;
    border-collapse:collapse !important;
    margin-top:5px !important;
}

.print-table thead th{
    background:#012778fa !important;
    color:#ffffff !important;
    padding:8px 6px !important;
    border:1px solid #cbd5e1 !important;
    font-weight:600 !important;
    text-align:left !important;
}

.print-table tbody td{
    padding:6px !important;
    border:1px solid #e2e8f0 !important;
    color:#1e293b !important;
}

.print-table tbody tr:nth-child(odd){
    background:#f8fafc !important;
}

.print-footer{
    margin-top:12px;
    text-align:center;
    font-size:10px;
    color:#012778fa;
    border-top:1px solid #cbd5e1;
    padding-top:6px;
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
        
     /* Corrected Professional Blue Theme */
.kpi-card-brand {
    background: linear-gradient(135deg, #012778, #001a52);
    border: 1px solid #012778;
    color: #ffffff;
}

.kpi-card-brand .kpi-value, 
.kpi-card-brand .kpi-sub-value, 
.kpi-card-brand .kpi-label {
    color: #ffffff !important; /* Ensures text stays white against the blue background */
}

.kpi-brand-icon {
    background: #ffffff;
    color: #012778fa;
}
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-content" style=" margin-bottom:5%">
        <div class="page-header">
            <h1 class="page-title">
                BTU & Thermal Energy</h1>
        </div>

        <div class="dashboard-card">
    <div class="card-header">
        <div class="card-title">
            Thermal Energy Summary
        </div>
        <div class="live-badge">
            Live Updates
        </div>
    </div>

    <div class="heatmap-grid">

        <!-- Total BTU -->
        <div class="heatmap-block heat-red">
            <div class="block-top">
                <div class="block-name">
                    Total BTU Today
                </div>
                <div class="status-pill red">
                    <span class="dot"></span>Live
                </div>
            </div>

            <div class="heat-value">
                488.2 <span>kBTU</span>
            </div>

            <div class="heat-footer">
                <div class="metric-pill metric-temp">
                    🔥 Thermal Load
                </div>
                <div class="metric-pill metric-flow">
                    ₹ 12,580
                </div>
            </div>
        </div>

        <!-- Avg Flow -->
        <div class="heatmap-block heat-orange">
            <div class="block-top">
                <div class="block-name">
                    Avg Flow Rate
                </div>
                <div class="status-pill orange">
                    <span class="dot"></span>Normal
                </div>
            </div>

            <div class="heat-value">
                150 <span>L/min</span>
            </div>

            <div class="heat-footer">
                <div class="metric-pill metric-temp">
                    💧 Average
                </div>
                <div class="metric-pill metric-flow">
                    Peak 185 L/min
                </div>
            </div>
        </div>

        <!-- Avg Delta-T -->
        <div class="heatmap-block heat-green">
            <div class="block-top">
                <div class="block-name">
                    Avg Δ-T
                </div>
                <div class="status-pill green">
                    <span class="dot"></span>Efficient
                </div>
            </div>

            <div class="heat-value">
                3.8 <span>°C</span>
            </div>

            <div class="heat-footer">
                <div class="metric-pill metric-temp">
                    🌡 Temperature
                </div>
                <div class="metric-pill metric-flow">
                    Efficiency 92%
                </div>
            </div>
        </div>

        <!-- Total Cost -->
        <div class="heatmap-block heat-blue">
            <div class="block-top">
                <div class="block-name">
                    Total Cost
                </div>
                <div class="status-pill blue">
                    <span class="dot"></span>Today
                </div>
            </div>

            <div class="heat-value">
                ₹ 4,882 <span>INR</span>
            </div>

            <div class="heat-footer">
                <div class="metric-pill metric-temp">
                    ₹ 10 / kBTU
                </div>
                <div class="metric-pill metric-flow">
                    Running Cost
                </div>
            </div>
        </div>

    </div>
</div>


        <div class="dashboard-card">
            <div class="card-header">
                <div class="card-title">
                    Block-wise Thermal Heatmap</div>
                <div class="live-badge">
                    Live Updates</div>
            </div>
            <div class="heatmap-grid">
                <div class="heatmap-block heat-red">
                    <div class="block-top">
                        <div class="block-name">
                            Block A</div>
                        <div class="status-pill red">
                            <span class="dot"></span>High Load</div>
                    </div>
                    <div class="heat-value">
                        142.5 <span>kBTU</span></div>
                    <div class="heat-footer">
                        <div class="metric-pill metric-temp">
                            🌡 Δ-T 5.2°C</div>
                        <div class="metric-pill metric-flow">
                            💧 220 L/min</div>
                    </div>
                </div>
                <div class="heatmap-block heat-orange">
                    <div class="block-top">
                        <div class="block-name">
                            Block B</div>
                        <div class="status-pill orange">
                            <span class="dot"></span>Normal</div>
                    </div>
                    <div class="heat-value">
                        98.7 <span>kBTU</span></div>
                    <div class="heat-footer">
                        <div class="metric-pill metric-temp">
                            🌡 Δ-T 4.3°C</div>
                        <div class="metric-pill metric-flow">
                            💧 180 L/min</div>
                    </div>
                </div>
            </div>
        </div>
        <div class="dashboard-row">
            <div class="dashboard-card">
                <div class="card-header">
                    <div class="card-title">
                        BTU by Block</div>
                </div>
                <div class="chart-wrapper">
                    <div class="chart-body">
                        <!-- Grid Lines -->
                        <div class="grid-line grid-1">
                        </div>
                        <div class="grid-line grid-2">
                        </div>
                        <div class="grid-line grid-3">
                        </div>
                        <div class="grid-line grid-4">
                        </div>
                        <!-- Line Chart -->
                        <svg class="line-chart" viewbox="0 0 600 260" preserveaspectratio="none">

                <!-- Area Fill -->
                <defs>
                    <linearGradient id="lineGradient" x1="0" y1="0" x2="0" y2="1">
                        <stop offset="0%" stop-color="#ff7b00" stop-opacity="0.45"/>
                        <stop offset="100%" stop-color="#ff7b00" stop-opacity="0"/>
                    </linearGradient>
                </defs>

                <!-- Filled Area -->
                <path class="area-path"
                    d="M40 190 
                       L120 140 
                       L200 165 
                       L280 90 
                       L360 120 
                       L440 70 
                       L520 110
                       L520 260
                       L40 260 Z">
                </path>

                <!-- Main Line -->
                <polyline class="line-path"
                    points="
                    40,190
                    120,140
                    200,165
                    280,90
                    360,120
                    440,70
                    520,110">
                </polyline>

                <!-- Dots -->
                <circle cx="40" cy="190" r="6"></circle>
                <circle cx="120" cy="140" r="6"></circle>
                <circle cx="200" cy="165" r="6"></circle>
                <circle cx="280" cy="90" r="6"></circle>
                <circle cx="360" cy="120" r="6"></circle>
                <circle cx="440" cy="70" r="6"></circle>
                <circle cx="520" cy="110" r="6"></circle>

            </svg>
                    </div>
                    <!-- X Axis -->
                    <div class="x-axis">
                        <span>B1</span> <span>B2</span> <span>B3</span> <span>B4</span> <span>B5</span>
                        <span>B6</span> <span>B7</span>
                    </div>
                </div>
            </div>
            <div class="dashboard-card">
                <div class="card-header">
                    <div class="card-title">
                        Δ-T Performance</div>
                </div>
                <div class="legend">
                    <div class="legend-item">
                        <span class="legend-dot blue"></span>Actual Δ-T</div>
                    <div class="legend-item">
                        <span class="legend-dot green"></span>Target Δ-T</div>
                </div>
                <div class="summary-box">
                    <div class="summary-head">
                        <span>Block Parameter</span><span>Variance Status</span></div>
                    <div class="summary-row">
                        <span>B1</span><span class="success-text">Optimal (5.2°C)</span></div>
                    <div class="summary-row">
                        <span>B2</span><span class="success-text">Optimal (4.3°C)</span></div>
                    <div class="summary-row">
                        <span>B3 to B6 Range</span><span class="info-text">Within Boundary</span></div>
                </div>
            </div>
        </div>
        <div class="dashboard-card">
            <div class="card-header">
                <div class="card-title">
                    Detailed Block Data</div>
            </div>
            <div class="table-wrapper">
                <table class="data-table" id="tblThermalEnergySummary">
                    <thead>
                        <tr>
                            <th>
                                Block
                            </th>
                            <th>
                                BTU
                            </th>
                            <th>
                                Flow (L/Min)
                            </th>
                            <th>
                                Supply (°C)
                            </th>
                            <th>
                                Return (°C)
                            </th>
                            <th>
                                Δ-T (°C)
                            </th>
                            <th>
                                Cost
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
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContaintEndassett" runat="server">
    <script src="assets/js/ThermalEnergySummary_init.js" type="text/javascript"></script>
    <script type="text/javascript">
        $(document).ready(function () {
            ThermalEnergyDashboard.init();
        });
    </script>
</asp:Content>
