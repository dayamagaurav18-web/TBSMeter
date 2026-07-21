<%@ Page Title="" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="AlertsAndEventsDashboard.aspx.cs" Inherits="AlertsAndEventsDashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="Server">
    <style>
        /* =========================
   SYSTEM ALERTS UI
========================= */
        
        .alert-row
        {
            transition: all .25s ease;
            border-bottom: 1px solid #edf2f7;
        }
        
        .alert-row:hover
        {
            background: #f8fbff;
            transform: scale(1.002);
        }
        
        .alert-cell
        {
            padding: 18px 24px;
            vertical-align: middle;
        }
        
        /* =========================
   SEVERITY BADGE
========================= */
        
        .alert-badge
        {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 8px 14px;
            border-radius: 12px;
            font-size: 13px;
            font-weight: 700;
            box-shadow: 0 2px 4px rgba(0,0,0,0.04);
        }
        
        .alert-badge i
        {
            font-size: 13px;
        }
        
        /* =========================
   TITLE & DESC
========================= */
        
        .alert-title
        {
            font-size: 16px;
            font-weight: 700;
            color:#012778fa;
            margin-bottom: 6px;
        }
        
        .alert-desc
        {
            color: #012778fa;
            font-size: 13px;
            line-height: 1.6;
        }
        
        /* =========================
   METRICS TAG
========================= */
        
        .alert-impact
        {
            display: inline-flex;
            align-items: center;
            padding: 6px 12px;
            border-radius: 10px;
            background: #f1f5f9;
            border: 1px solid #dbe4ee;
            color: #334155;
            font-size: 12px;
            font-weight: 600;
        }
        
        /* =========================
   BUTTON
========================= */
        
        .alert-btn
        {
            border: none;
            background: linear-gradient(135deg,#0f172a,#1e3a8a);
            color: #fff;
            padding: 10px 18px;
            border-radius: 10px;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            transition: all .25s ease;
            box-shadow: 0 4px 10px rgba(15,23,42,.15);
        }
        
        .alert-btn:hover
        {
            transform: translateY(-2px);
            box-shadow: 0 8px 18px rgba(15,23,42,.25);
        }
        
        /* =========================
   LOGGED STATUS
========================= */
        
        .alert-logged
        {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            color: #64748b;
            font-size: 13px;
            font-weight: 600;
        }
        
        .alert-logged i
        {
            color: #22c55e;
        }
        
        /* =========================
   CARD EFFECT
========================= */
        
        .alerts-card
        {
            background: #fff;
            border-radius: 18px;
            overflow: hidden;
            border: 1px solid #e2e8f0;
            box-shadow: 0 10px 30px rgba(15,23,42,.05), 0 2px 6px rgba(15,23,42,.03);
        }
        
        /* =========================
   RESPONSIVE
========================= */
        
        @media (max-width:768px)
        {
        
            .alert-title
            {
                font-size: 14px;
            }
        
            .alert-desc
            {
                font-size: 12px;
            }
        
            .alert-btn
            {
                padding: 8px 12px;
            }
        }
        
       .alert-btn{
    background:#ffffff !important;
    border:1px solid #dbe2ea !important;
    border-radius:10px !important;
    padding:8px 12px !important;
    margin-right:6px !important;
    transition:0.3s;
    box-shadow:0 2px 5px rgba(0,0,0,0.05);
}

.alert-btn:hover{
    transform:translateY(-2px);
    box-shadow:0 6px 14px rgba(0,0,0,0.10);
}

.alert-btn img{
    display:block;
}

        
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

/* =========================
   SEARCH BOX
========================= */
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

/* =========================
   SHOW RECORD DROPDOWN
========================= */
.dataTables_length label
{
    font-weight: 600;
    color: #334155;
}

.dataTables_length select
{
    border: 1px solid #dbe4ee !important;
    border-radius: 10px !important;
    padding: 6px 10px !important;
    margin: 0 6px;
    outline: none !important;
    box-shadow: none !important;
}

/* =========================
   PAGINATION
========================= */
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

/* =========================
   RESPONSIVE MOBILE
========================= */
@media(max-width:768px)
{
    .dataTables_wrapper .dataTables_length,
    .dataTables_wrapper .dataTables_filter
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

/* =========================================================================
   SYSTEM ALERTS UI OVERRIDES
   ========================================================================= */
.alert-row {
    transition: all .25s ease;
    border-bottom: 1px solid #edf2f7;
}

.alert-row:hover {
    background: #f8fbff;
}

.data-table th {
    background-color: #f8fafc !important;
    color: #64748b !important;
    font-weight: 600 !important;
    text-transform: uppercase;
    font-size: 11px !important;
    letter-spacing: 0.5px;
    padding: 12px 16px !important;
    border-bottom: 1px solid #e2e8f0 !important;
}

#alertsTable tbody td {
    padding: 14px 16px !important;
    vertical-align: middle !important;
    color: #012778fa  !important;
    font-size: 13px;
}

/* =========================================================================
   SEVERITY BADGES (Exact Matching Styling)
   ========================================================================= */
.severity-badge {
    display: inline-block;
    padding: 6px 12px;
    border-radius: 6px;
    font-weight: 700;
    font-size: 12px;
    text-align: center;
    min-width: 100px;
}

/* =========================================================================
   FILTER BAR LAYOUT UTILITIES
   ========================================================================= */
.filter-wrapper-bar {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 15px;
    padding: 16px;
    background: #ffffff;
    border-bottom: 1px solid #f1f5f9;
}

.severity-filter-box {
    display: flex;
    flex-wrap: wrap;
    gap: 16px;
    align-items: center;
}

.severity-filter-box label {
    display: flex;
    align-items: center;
    gap: 6px;
    font-size: 13px;
    font-weight: 500;
    color: #012778;
    cursor: pointer;
    user-select: none;
}

.severity-filter-box input[type="checkbox"] {
    accent-color: #2563eb;
    width: 15px;
    height: 15px;
    cursor: pointer;
}

/* =========================================================================
   DATATABLES CONTROLS OVERRIDES
   ========================================================================= */
.dt-buttons-container {
    display: flex;
    gap: 6px;
    align-items: center;
}

.alert-btn {
    background: #ffffff !important;
    border: 1px solid #e2e8f0 !important;
    border-radius: 8px !important;
    padding: 6px 10px !important;
    cursor: pointer;
    transition: all 0.2s;
}

.alert-btn:hover {
    background: #f8fafc !important;
    border-color: #cbd5e1 !important;
    transform: translateY(-1px);
}

.dataTables_filter {
    margin-bottom: 0 !important;
    float: right !important;
}

.dataTables_filter input {
    border: 1px solid #cbd5e1 !important;
    border-radius: 8px !important;
    padding: 6px 12px !important;
    outline: none !important;
    min-width: 200px;
    font-size: 13px;
}

.dataTables_filter input:focus {
    border-color: #2563eb !important;
    box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.15) !important;
}
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="page-content" style="padding: 20px; background: #f8fafc;">
        
        <div class="alerts-card">
            
            <div class="filter-wrapper-bar">
                
                <div id="severityFilterContainer" class="severity-filter-box">
                    <span style="font-weight: 600; color:#012778fa; font-size: 13px;">Filter by Severity:</span>
                    
                    <label><input type="checkbox" class="severity-chk" value="Investment" /> Investment (<span id="cnt-Investment">0</span>)</label>
                    <label><input type="checkbox" class="severity-chk" value="Solar" /> Solar (<span id="cnt-Solar">0</span>)</label>
                    <label><input type="checkbox" class="severity-chk" value="Optimization" /> Optimization (<span id="cnt-Optimization">0</span>)</label>
                    <label><input type="checkbox" class="severity-chk" value="Maintenance" /> Maintenance (<span id="cnt-Maintenance">0</span>)</label>
                    <label><input type="checkbox" class="severity-chk" value="Critical" /> Critical (<span id="cnt-Critical">0</span>)</label>
                </div>
                
                <div id="customButtonsTarget" class="dt-buttons-container"></div>
            </div>

            <div style="padding: 0 16px 16px 16px; background: #ffffff;">
                <table id="alertsTable" class="data-table" style="width: 100%; border-collapse: collapse;">
                    <thead>
                        <tr>
                            <th style="width: 15%;">Severity</th>
                            <th style="width: 45%;">Alert</th>
                            <th style="width: 15%;">Impact</th>
                            <th style="width: 15%;">Alert Date Time</th>
                            <th style="width: 10%; text-align: right;">Action</th>
                        </tr>
                    </thead>
                    <tbody id="alertsBody">
                        </tbody>
                </table>
            </div>

        </div>
    </div>
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContaintEndassett" runat="server">
    <script src="assets/js/LoadSystemAlerts_init.js" type="text/javascript"></script>
    <script type="text/javascript">
        $(document).ready(function () {
            LoadSystemAlerts.init(1);
        });
    </script>
</asp:Content>
