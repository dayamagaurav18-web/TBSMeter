<%@ Page Title="" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="MachineMonitoring.aspx.cs" Inherits="MachineMonitoring" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="Server">
    <style>
        /* =========================================
            TWO CARD LAYOUT (Tables Container)
        ========================================= */
        .system-row
        {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-top: 24px;
        }
        
        /* =========================================
            TABLE MONITOR CARD DESIGN
        ========================================= */
        .monitor-card
        {
            background: #ffffff;
            border-radius: 16px;
            padding: 18px;
            box-shadow: 0 4px 18px rgba(0,0,0,0.08);
            border: 1px solid #edf0f7;
            overflow-x: auto;
        }
        
        
        .alert-btn
        {
            background: #ffffff !important;
            border: 1px solid #dbe2ea !important;
            border-radius: 10px !important;
            padding: 8px 12px !important;
            margin-right: 6px !important;
            transition: 0.3s;
            box-shadow: 0 2px 5px rgba(0, 0, 0, 0.05);
        }

        /* =========================================
            DATATABLES CUSTOM STYLING
        ========================================= */
        .dataTables_wrapper .dataTables_length
        {
            float: left !important;
            margin-bottom: 15px;
        }
        
        .dataTables_wrapper .dataTables_filter
        {
            float: right !important;
            text-align: right !important;
            margin-bottom: 15px;
        }
        
        .dataTables_filter label
        {
            font-weight: 600;
            color: #334155;
        }
        
        .dataTables_filter input
        {
            border: 1px solid #dbe4ee !important;
            border-radius: 10px !important;
            padding: 8px 12px !important;
            outline: none !important;
            box-shadow: none !important;
            margin-left: 8px !important;
            min-width: 220px;
            transition: .3s;
        }
        
        .dataTables_filter input:focus
        {
            border-color: #0b4d85 !important;
            box-shadow: 0 0 0 3px rgba(11,77,133,0.12) !important;
        }
        
        .dataTables_length label
        {
            font-weight: 600;
            color: #334155;
        }
        
        .dataTables_length select
        {
            border: 1px solid #dbe4ee !important;
            border-radius: 10px !important;
            padding: 9px 10px !important;
            margin: 0 6px;
            outline: none !important;
            box-shadow: none !important;
        }
        
        .dataTables_paginate
        {
            margin-top: 15px;
        }
        
        .dataTables_paginate .paginate_button
        {
            border-radius: 10px !important;
            margin: 0 3px;
            border: none !important;
            padding: 6px 12px !important;
        }
        
        .dataTables_paginate .paginate_button.current
        {
            background: #fff !important;
            color: #fff;
        }
        
        @media (max-width:768px)
        {
            .dataTables_wrapper .dataTables_length, .dataTables_wrapper .dataTables_filter
            {
                float: none !important;
                text-align: left !important;
                width: 100%;
            }
        
            .dataTables_filter input
            {
                width: 100% !important;
                margin-left: 0 !important;
                margin-top: 8px;
            }
        }
        
        /* =========================================
            EQUIPMENT CARDS LAYOUT (Grid wrapper)
        ========================================= */
        #machineGrid
        {
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(320px, 1fr));
            gap: 24px;
           
            padding: 24px;
            box-sizing: border-box;
            width: 100%;
            border-radius: 16px;
        }
        
        .chiller-card
        {
            background: #ffffff;
            border-radius: 16px;
            box-shadow: 0 4px 12px rgba(0, 0, 0, 0.03);
            border: 1px solid #f1f5f9;
            width: 100%;
            padding: 24px;
            display: flex;
            flex-direction: column;
            box-sizing: border-box;
            transition: transform 0.2s ease, box-shadow 0.2s ease;
        }

        .chiller-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 16px rgba(0, 0, 0, 0.06);
        }
        
        .chiller-header
        {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 20px;
        }
        
        .chiller-name
        {
            font-size: 18px;
            font-weight: 700;
            color: #012778fa;
            margin-bottom: 4px;
        }
        
        .chiller-dept
        {
            font-size: 13px;
            color: #94a3b8;
        }
        
        .status-badge
        {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 0.5px;
            white-space: nowrap;
        }
        
        .status-on
        {
            background-color: #d1fae5;
            color: #065f46;
        }
        
        .status-off
        {
            background-color: #f1f5f9;
            color: #64748b;
        }
        
        .status-icon-check
        {
            font-size: 10px;
            background: #10b981;
            color: white;
            border-radius: 50%;
            width: 14px;
            height: 14px;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        
        .status-dot-off
        {
            width: 8px;
            height: 8px;
            background-color: #94a3b8;
            border-radius: 50%;
        }
        
        .chiller-metrics-grid
        {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 14px;
            margin-bottom: 20px;
        }
        
        .metric-box
        {
            background-color: #f8fafc;
            border-radius: 12px;
            padding: 14px 16px;
            display: flex;
            flex-direction: column;
        }
        
        .metric-label
        {
            font-size: 11px;
            font-weight: 600;
            color: #94a3b8;
            letter-spacing: 0.5px;
            text-transform: uppercase;
            margin-bottom: 6px;
        }
        
        .metric-value
        {
            font-size: 18px;
            font-weight: 700;
            color: #0f172a;
        }
        
        .chiller-separator
        {
            border-top: 1px dashed #e2e8f0;
            margin-bottom: 16px;
            width: 100%;
        }
        
        .chiller-footer
        {
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .load-label
        {
            font-size: 13px;
            color: #94a3b8;
        }
        
        .load-value
        {
            font-size: 16px;
            font-weight: 700;
            color: #2563eb;
        }
        
        /* =====================================================
   POPUP DESIGN
===================================================== */

.trend-popup{

    border-radius:20px;
    border:none;
    overflow:hidden;
}

.trend-filter{

    width:140px;
    border-radius:12px;
    font-size:14px;
    font-weight:600;
}

.chart-card{

    background:#ffffff;
    border:1px solid #e2e8f0;
    border-radius:18px;
    padding:18px;
    height:350px;
}

/* =====================================================
   CLICKABLE VALUES
===================================================== */

.trend-value{

    cursor:pointer;
    color:#2563eb;
    font-weight:700;
    transition:0.3s;
}

.trend-value:hover{

    text-decoration:underline;
}
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="Server">
    <div class="page-content">
        <div class="page active" id="page-machine" style="">
            
            <div class="page-header">
                <div>
                    <h1 class="page-title">Asset Monitoring</h1>
                    <p class="page-subtitle">Real-time equipment status</p>
                </div>
                <div class="page-actions">
                    
                </div>
            </div>
            
            <div id="machineGrid"></div>
            
            <div class="system-row" style="padding-bottom: 5% !important; width: 100%; display: flex; flex-direction: column; gap: 24px;">

    <div class="monitor-card" id="cardChilledWaterSystemTable" style="display: none; width: 100%; box-sizing: border-box; clear: both;">
        <div class="card-title" style="margin-bottom: 16px;">
            Chilled Water System
        </div>
        <table class="data-table" id="tblChilledWaterSystem" style="width: 100%; border-collapse: collapse;">
            <thead>
                <tr>
                    <th>Parameter</th>
                    <th>Chiller 01</th>
                    <th>Chiller 02</th>
                    <th>Chiller 03</th>
                   
                </tr>
            </thead>
            <tbody id="chilledWaterBody">
            </tbody>
        </table>
    </div>

    <div class="monitor-card" id="cardHeatWaterSystemTable" style="display: none; width: 100%; box-sizing: border-box; clear: both;">
        <div class="card-title" style="margin-bottom: 16px;">
           Heat Water System
        </div>
        <table class="data-table" id="tblHeatWaterSystem" style="width: 100%; border-collapse: collapse;">
            <thead>
                <tr>
                    <th>Parameter</th>
                    <th>Heat Pump 01</th>
                    <th>Heat Pump 02</th>
                </tr>
            </thead>
            <tbody id="heatWaterBody">
            </tbody>
        </table>
    </div>
   
</div>
        </div>
    </div>
</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="MainContaintEndassett" runat="Server">
<link rel="stylesheet"
      href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>

    <script src="assets/js/MachineMonitoring_init.js" type="text/javascript"></script>
    <script src="assets/js/LoadHeatWaterSystemAndChilledWaterSystemData_init.js" type="text/javascript"></script>
    <script type="text/javascript">
        $(document).ready(function () {
            MachineMonitoring.init(1);
            LoadHeatWaterAndChilledWaterSystemData.init(1);
        });
    </script>
</asp:Content>