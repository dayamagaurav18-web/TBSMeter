<%@ Page Title="" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="ExecutiveDashboard.aspx.cs" Inherits="ExecutiveDashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="Server">
    <style type="text/css">
        
        /* Normal dropdown */
.form-select {
   
    height: 40px;
    padding: 6px 12px;
    border: 1px solid #ced4da;
    border-radius: 4px;
    background-color: #fff;
    color: #212529;
    font-size: 14px;
    cursor: pointer;
}

/* Apply date-control style when disabled */
.form-select:disabled,
.form-select[disabled] {
    width: 100%;
    height: 40px;
    padding: 6px 12px;
    border: 1px solid #d6d6d6;
    border-radius: 4px;
    background-color: #f5f5f5;
    color: #6c757d;
    cursor: not-allowed;
    opacity: 1;
}
        .pq-grid
        {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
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
        
        body
        {
            background: var(--highcharts-background-color);
            color: var(--highcharts-neutral-color-100);
        }
        
        .highcharts-figure, .highcharts-data-table table
        {
            min-width: 310px;
            max-width: 500px;
            margin: 1em auto;
        }
        
        .highcharts-data-table table
        {
            border-collapse: collapse;
            border: 1px solid var(--highcharts-neutral-color-10, #e6e6e6);
            margin: 10px auto;
            text-align: center;
            width: 100%;
            max-width: 500px;
        }
        
        .highcharts-data-table caption
        {
            padding: 1em 0;
            font-size: 1.2em;
            color: var(--highcharts-neutral-color-60, #666);
        }
        
        .highcharts-data-table th
        {
            font-weight: 600;
            padding: 0.5em;
        }
        
        .highcharts-data-table td, .highcharts-data-table th, .highcharts-data-table caption
        {
            padding: 0.5em;
        }
        
        .highcharts-data-table thead tr, .highcharts-data-table tbody tr:nth-child(even)
        {
            background: var(--highcharts-neutral-color-3, #f7f7f7);
        }
        
        .highcharts-description
        {
            margin: 0.3rem 10px;
        }
    </style>
    <style>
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
        
        
        
        .pq-tile
        {
            display: flex;
            align-items: center;
            padding: 15px;
            border-radius: 12px;
            gap: 15px;
        }
        
        .card-icon
        {
            width: 45px;
            height: 45px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 8px;
            color: #ffffff;
            font-size: 20px;
        }
        
        .pq-label
        {
            font-size: 0.75rem;
            color: #012778fa;
            font-weight: 600;
        }
        
        .pq-value
        {
            font-size: 1.25rem;
            font-weight: 800;
            color: #012778fa;
        }
        
        
        .filter-bar
        {
            display: flex;
            align-items: center;
            gap: 12px;
            background: #ffffff;
            padding: 7px 20px;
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
            color: #012778fa;
        }
        .btn-primary
        {
            background-color: #2563eb;
            color: white;
            padding: 8px 16px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            display: flex;
            align-items: center;
            gap: 6px;
            transition: background 0.2s;
        }
        .btn-primary:hover
        {
            background-color: #1d4ed8;
        }
        .periodsummary
        {
            display: grid;
            grid-template-columns: repeat(1, 1fr);
            gap: 16px;
            margin-bottom: 20px;
        }
        
        #peakDemandGauge, #powerFactorGauge
        {
            display: flex;
            justify-content: center;
            align-items: center;
            width: 100%;
        }
        
        .theme-green
        {
            background-color: #ecfdf5;
        }
        .theme-green .card-icon
        {
            background-color: #10b981;
        }
        
        /* Blue Theme */
        .theme-blue
        {
            background-color: #eff6ff;
        }
        .theme-blue .card-icon
        {
            background-color: #2563eb;
        }
        
        /* Yellow Theme */
        .theme-yellow
        {
            background-color: #fff9e6;
        }
        .theme-yellow .card-icon
        {
            background-color: #ffc107;
        }
        
        /* Red Theme */
        .theme-red
        {
            background-color: #fef2f2;
        }
        .theme-red .card-icon
        {
            background-color: #ef4444;
        }
        
        /* Icon styles (placeholder for your icons) */
        .pq-icon
        {
            width: 40px;
            height: 40px;
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="Server">
    <div class="page-content" style="padding-top: 5px;">
        <div class="page active" id="page-dashboard">
            <div class="page-header" style="margin-bottom: 5px;">
                <div>
                    <h1 class="page-title">
                        Dashboard</h1>
                </div>
                 <div class="page-actions">
                    <div class="toggle-container" style="display: flex; align-items: center; gap: 8px;">
                        <div class="toggle-option active" data-mode="energy">
                            Energy (kWh)
                        </div>
                        <div class="toggle-option" data-mode="kvah" style="display: none;">
                            KVAH
                        </div>
                        <div class="toggle-option" data-mode="cost" style="display: none;">
                            Cost
                        </div>
                    </div>

                     <asp:TextBox ID="txtFilterData" runat="server" ClientIDMode="Static" AutoPostBack="false" class="date-control" type="date" style="height: 40px;"></asp:TextBox>
                </div>
            </div>
            
            <%--<div class="alerts-banner" id="alertBanner">
                <div style="width: 34px; height: 34px; background: rgba(245,158,11,.2); border-radius: 7px;
                    display: flex; align-items: center; justify-content: center; color: #D97706;
                    flex-shrink: 0;">
                    <i class="fas fa-exclamation-triangle"></i>
                </div>
                <div style="flex: 1; min-width: 200px;">
                    <div style="font-size: 13px; font-weight: 600; color: #92400E; margin-bottom: 2px;">
                        3 Active Alerts Require Attention</div>
                    <div style="font-size: 11px; color: #A16207;">
                        Peak demand 95% | Compressor #2 temp | PF dip Line 3</div>
                </div>
                <div style="display: flex; gap: 8px; flex-shrink: 0;">
                    <button style="padding: 5px 11px; background: white; border: 1px solid #D97706; color: #D97706;
                        border-radius: 6px; font-size: 11px; font-weight: 500; cursor: pointer;" onclick="window.location.href='AlertsAndEventsDashboard.aspx';">
                        View All</button>
                    <button style="padding: 5px 11px; background: #D97706; border: none; color: white;
                        border-radius: 6px; font-size: 11px; font-weight: 500; cursor: pointer;" onclick="window.location.href='AlertsAndEventsDashboard.aspx';">
                        Acknowledge</button>
                </div>
            </div>--%>
            <div class="period-summary">
                <div class="card" style="background: linear-gradient(135deg,var(--primary-blue),var(--deep-blue));
                    color: white; cursor: pointer;">
                    <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px;">
                        <div style="font-size: 11px; text-transform: uppercase; letter-spacing: 1px; opacity: .8;">
                            Today's Energy
                        </div>
                        <div class="kpi-trend" id="todayConsumptionFactor">
                            0.0%
                        </div>
                    </div>
                    <div style="font-size: 26px; font-weight: 700; margin-bottom: 5px;" class="mono">
                        <span class="energy-value" id="todayEnergy"></span><span class="cost-value" id="todayKVAH">
                        </span>
                    </div>
                    <div style="font-size: 12px; opacity: .9; margin-bottom: 18px;">
                        Total Consumption
                    </div>
                    <div style="display: grid; grid-template-columns: repeat(2,1fr); gap: 10px; padding-top: 14px;
                        border-top: 1px solid rgba(255,255,255,.2);">
                        <div style="text-align: center;">
                            <div style="font-size: 9px; opacity: .7; margin-bottom: 3px;">
                                Average Power Factor
                            </div>
                            <div style="font-size: 15px; font-weight: 600;" class="mono" id="todayPF">
                            </div>
                        </div>
                        <div style="text-align: center;">
                            <div style="font-size: 9px; opacity: .7; margin-bottom: 3px;">
                                Average Demand (kW)
                            </div>
                            <div style="font-size: 15px; font-weight: 600; color: #FCD34D;" class="mono" id="todayDemand">
                            </div>
                        </div>
                    </div>
                </div>
                <!-- MONTHLY -->
                <div class="card" style="cursor: pointer;">
                    <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px;">
                        <div style="font-size: 11px; text-transform: uppercase; letter-spacing: 1px; color: var(--text-secondary);">
                            Month to Date
                        </div>
                        <div class="kpi-trend" id="monthlyConsumptionFactor">
                            0.0%</div>
                    </div>
                    <div style="font-size: 24px; font-weight: 700; margin-bottom: 5px;" class="mono">
                        <span class="energy-value" id="monthlyEnergy"></span><span class="cost-value" id="monthlyKVAH">
                        </span>
                    </div>
                    <div style="font-size: 12px; color: var(--text-secondary); margin-bottom: 18px;">
                        Total Consumption
                    </div>
                    <div style="display: grid; grid-template-columns: repeat(2,1fr); gap: 10px; padding-top: 14px;
                        border-top: 1px solid var(--border-color);">
                        <div style="text-align: center;">
                            <div style="font-size: 9px; color: var(--text-secondary); margin-bottom: 3px;">
                                Average Power Factor
                            </div>
                            <div class="mono" style="font-size: 13px; font-weight: 600;" id="monthlyPF">
                            </div>
                        </div>
                        <div style="text-align: center;">
                            <div style="font-size: 9px; color: var(--text-secondary); margin-bottom: 3px;">
                                Average Demand (kW)
                            </div>
                            <div class="mono" style="font-size: 13px; font-weight: 600; color: var(--warning);"
                                id="monthlyDemand">
                            </div>
                        </div>
                    </div>
                </div>
                <!-- QUARTERLY -->
                <div class="card" style="cursor: pointer;">
                    <div style="display: flex; align-items: center; justify-content: space-between; margin-bottom: 18px;">
                        <div style="font-size: 11px; text-transform: uppercase; letter-spacing: 1px; color: var(--text-secondary);">
                            Quarter to Date
                        </div>
                        <div class="kpi-trend" id="quarterlyConsumptionFactor">
                            0.0%</div>
                    </div>
                    <div style="font-size: 24px; font-weight: 700; margin-bottom: 5px;" class="mono">
                        <span class="energy-value" id="quarterlyEnergy"></span><span class="cost-value" id="quarterlyKVAH">
                        </span>
                    </div>
                    <div style="font-size: 12px; color: var(--text-secondary); margin-bottom: 18px;">
                        Total Consumption
                    </div>
                    <div style="display: grid; grid-template-columns: repeat(2,1fr); gap: 10px; padding-top: 14px;
                        border-top: 1px solid var(--border-color);">
                        <div style="text-align: center;">
                            <div style="font-size: 9px; color: var(--text-secondary); margin-bottom: 3px;">
                                Average Power Factor
                            </div>
                            <div class="mono" style="font-size: 13px; font-weight: 600;" id="quarterlyPF">
                            </div>
                        </div>
                        <div style="text-align: center;">
                            <div style="font-size: 9px; color: var(--text-secondary); margin-bottom: 3px;">
                                Average Demand (kW)
                            </div>
                            <div class="mono" style="font-size: 13px; font-weight: 600; color: var(--warning);"
                                id="quarterlyDemand">
                            </div>
                        </div>
                    </div>
                </div>
                <div class="card" style="cursor: pointer;">

    <div style="display:flex; justify-content:space-between; margin-bottom:18px;">
        <div style="font-size:11px; text-transform:uppercase;">
            Year To Date
        </div>

        <div class="kpi-trend" id="yearlyConsumptionFactor">
            0.0%
        </div>
    </div>

    <!-- MAIN VALUE -->
    <div style="font-size:24px; font-weight:700; margin-bottom:5px;" class="mono">

        <span class="energy-value" id="lblYearlyEnergy">0</span>
        <span class="cost-value" id="lblYearlyCost">0</span>

    </div>

    <div style="font-size:12px; color:var(--text-secondary); margin-bottom:18px;">
        Total Consumption
    </div>

    <!-- PROGRESS -->
    <div style="display:grid; grid-template-columns:repeat(2,1fr); gap:10px; padding-top:14px; border-top:1px solid var(--border-color);">

        <div style="text-align:center;">

            <div style="font-size:9px; color:var(--text-secondary); margin-bottom:3px;">
                Average Power Factor
            </div>

            <div class="mono" style="font-size:13px; font-weight:600;" id="lblYearlyValue1">
                0
            </div>

        </div>

        <div style="text-align:center;">

            <div style="font-size:9px; color:var(--text-secondary); margin-bottom:3px;">
                Average Demand (kW)
            </div>

            <div class="mono" style="font-size:13px; font-weight:600; color:var(--warning);" id="lblYearlyValue2">
                0
            </div>

        </div>

    </div>
</div>
            </div>




            <div class="periodsummary" style="display: flex; justify-content: space-between;
                align-items: center; gap: 15px; flex-wrap: wrap; margin-bottom: 6px;">
                <!-- Left Side Filters -->
                <div class="filter-bar" style="display: flex; align-items: center; gap: 10px; flex-wrap: wrap;">
                    
                    <asp:DropDownList ID="ddlDateFilterMode"
                    runat="server"
                    ClientIDMode="Static"
                    CssClass="form-select"
                    AutoPostBack="false">
                    <asp:ListItem Text="Last 7 Days" Value="7" />
                    <asp:ListItem Text="Last 14 Days" Value="14" />
                    <asp:ListItem Text="Last 30 Days" Value="30" />
                    <asp:ListItem Text="Last 90 Days" Value="90" />
                </asp:DropDownList>
                                  
                    <asp:TextBox ID="txtFromDate" runat="server" ClientIDMode="Static" class="date-control" type="date" style="height: 40px;"></asp:TextBox>
                    <asp:TextBox ID="txtToDate" runat="server" ClientIDMode="Static" class="date-control" type="date"  style="height: 40px;"></asp:TextBox>
                    <asp:Button ID="btnViewDashboard" runat="server" Text="Search" class="btn btn-primary btn-sm" 
                        OnClientClick="return refreshExecutiveDashboard();" />
                </div>
                <!-- Right Side Toggle -->
               
            </div>


            <!-- KPI Cards -->
            <div class="cards-grid">
                <!-- Monthly Trend -->
                <div class="card span-2">
                    <div class="card-header">
                        <div>
                            <div class="card-title">
                                Monthly Consumption Trend</div>
                            <div class="card-subtitle">
                                Daily consumption for the selected date range</div>
                        </div>
                    </div>
                    <div class="chart-container">
                        <canvas id="monthlyTrendChart"></canvas>
                    </div>
                </div>
                <!-- Load Curve -->
                <div class="card span-2">
                    <div class="card-header">
                        <div>
                            <div class="card-title">
                                Demand Profile</div>
                            <div class="card-subtitle">
                                Hourly peak demand comparison</div>
                        </div>
                        <div class="card-actions" id="demandProfileModes">
                            <input type="button" class="card-btn active" data-compare-mode="Today" value="Today" />
                            <input type="button" class="card-btn" data-compare-mode="Week" value="Week" />
                            <input type="button" class="card-btn" data-compare-mode="Month" value="Month" />
                            <input id="demandProfileDate" class="date-control" type="date" title="Demand profile date" aria-label="Demand profile date" />
                        </div>
                    </div>
                    <div class="chart-container">
                        <canvas id="loadCurveChart"></canvas>
                    </div>
                </div>
                <!-- Department Chart -->
                <div class="card span-2">
                    <div class="card-header">
                        <div>
                            <div class="card-title">
                                Consumption Of Systems</div>
                            <div class="card-subtitle" id="deptChartSubtitle">
                                Consumption for the selected date range</div>
                        </div>
                    </div>
                    <div class="chart-container">
                        <canvas id="deptChart"></canvas>
                        <div id="deptChartEmpty" class="chart-empty-state" style="display: none;">
                            No consumption data available for the selected date range.</div>
                    </div>
                </div>
                <div class="card span-2">
                    <div class="card-header">
                        <div class="card-title">
                            Target vs Actual</div>
                        <div class="card-subtitle">
                            Monthly performance</div>
                    </div>
                    <div id="chartContainer" style="width: 100%; height: 300px; position: relative;">
                        <canvas id="targetVsActualChart"></canvas>
                    </div>
                    <div class="gauge-label">
                    </div>
                </div>
                <!-- Peak Demand -->
                <div class="card span-2">
                    <div class="card-header">
                        <div class="card-title">
                            Peak Demand</div>
                        <div class="card-subtitle" id="peakDemandSubtitle">
                            Peak load for the selected date range</div>
                    </div>
                    <div id="peakDemandGauge" style="width: 100%; text-align: center;">
                    </div>
                    <div class="gauge-label" id="peakDemandGaugeLabel">
                    </div>
                    <div class="card-subtitle" id="peakDemandTimeLabel" style="text-align: center;">
                    </div>
                </div>
                <!-- Power Factor -->
                <div class="card span-2">
                    <div class="card-header">
                        <div class="card-title">
                            Power Factor</div>
                        <div class="card-subtitle" id="powerFactorSubtitle">
                            Average power factor for the selected date range</div>
                    </div>
                    <div id="powerFactorGauge" style="width: 100%; text-align: center;">
                    </div>
                    <div class="gauge-label" id="powerFactorGaugeLabel">
                    </div>
                </div>
                <!-- Machine Table -->
                <div class="card span-4">
                    <div class="card-header">
                        <div>
                            <div class="card-title">
                                Asset Performance</div>
                            <div class="card-subtitle">
                                Live monitoring of critical equipment</div>
                        </div>
                        <div class="card-actions">
                            <input type="date" id="txtAssetPerformanceDate" class="date-control" style="height: 36px;" />
                        </div>
                    </div>
                    <div>
                        <table class="data-table" id="machineTable">
                            <thead>
                                <tr>
                                    <th>
                                        Status
                                    </th>
                                    <th>
                                        Machine
                                    </th>
                                    <th>
                                        Department
                                    </th>
                                    <th>
                                        Live kW
                                    </th>
                                    <th>
                                        Power Factor
                                    </th>
                                    <th>
                                        Today Energy
                                    </th>
                                    <th>
                                        Utilization
                                    </th>
                                    <th>
                                        Health
                                    </th>
                                </tr>
                            </thead>
                            <tbody>
                            </tbody>
                        </table>
                    </div>
                </div>
                <!-- Power Quality -->
                <div class="card span-4">
                    <div class="card-header">
                        <div>
                            <div class="card-title">
                                Grid Quality Indicators</div>
                            <div class="card-subtitle">
                                Real-time electrical parameters</div>
                        </div>
                    </div>
                    <div class="pq-grid" id="pqGrid">
                    </div>
                </div>
            </div>
        </div>
        <!-- /dashboard -->
    </div>
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContaintEndassett" runat="server">
    <script src="https://code.highcharts.com/highcharts.js"></script>
    <script src="https://code.highcharts.com/highcharts-more.js"></script>
    <%--<script src="assets/js/ExecutiveDashboard_init.js" type="text/javascript"></script>--%>

    <script src="assets/js/LoadExecutiveDashboardCardInformation_init.js" type="text/javascript"></script>
    <script src="assets/js/ExecutiveDashboardMonthlyConsumptionTrend_init.js" type="text/javascript"></script>
    <script src="assets/js/ExecutiveDashboardDemandProfile_init.js" type="text/javascript"></script>
    <script src="assets/js/ExecutiveDashboardConsumptionOfSystems_init.js" type="text/javascript"></script>
    <script src="assets/js/ExecutiveDashboardTargetVsActual_init.js" type="text/javascript"></script>
    <script src="assets/js/ExecutiveDashboardPeakDemandAndPowerFactorInformation_init.js" type="text/javascript"></script>
    <script src="assets/js/PlantLiveEnergyMetrics_init.js" type="text/javascript"></script>
    <script src="assets/js/AssetPerformance_init.js" type="text/javascript"></script>

    <script type="text/javascript">
        function refreshExecutiveDashboard() {
            var fromDate = $('#txtFromDate').val();
            var toDate = $('#txtToDate').val();

            if (!fromDate || !toDate || fromDate > toDate) {
                return false;
            }

            $('#txtFilterData').val(toDate);

            LoadExecutiveDashboardCardInformation.init(1, 'Energy', toDate);
            PlantLiveEnergyMetrics.init(1, 'Energy', toDate);
            ExecutiveDashboardMonthlyConsumptionTrend.init(fromDate, toDate);
            ExecutiveDashboardDemandProfile.init(toDate);
            ExecutiveDashboardConsumptionOfSystems.init(fromDate, toDate);
            ExecutiveDashboardTargetVsActual.init(fromDate, toDate);
            ExecutiveDashboardPeakDemandAndPowerFactorInformation.init(fromDate, toDate);

            return false;
        }

        // Disable the Search button while any dashboard widget request is in flight,
        // so a fast double-click can't fire a second overlapping burst of AJAX calls.
        $(document).ajaxStart(function () {
            $('#btnViewDashboard').prop('disabled', true);
        });
        $(document).ajaxStop(function () {
            $('#btnViewDashboard').prop('disabled', false);
        });

        $(document).on('change', '#ddlDateFilterMode', function () {
            var days = Number($(this).val());
            var toDate = new Date();
            var fromDate = new Date(toDate.getFullYear(), toDate.getMonth(), toDate.getDate());

            fromDate.setDate(fromDate.getDate() - (days - 1));
            $('#txtFromDate').val(formatDashboardDate(fromDate));
            $('#txtToDate').val(formatDashboardDate(toDate));
        });

        // Debounced so scrubbing through the date picker (arrow keys / spinner
        // clicks fire 'change' repeatedly) only triggers ONE pair of AJAX calls
        // after the user actually settles on a date, instead of one heavy
        // sp_GetExecutiveDashboardCardInformation + PlantLiveEnergyMetrics call
        // per intermediate value.
        var filterDateDebounceTimer = null;
        $(document).on('change', '#txtFilterData', function () {
            var reportFilterDate = $(this).val();
            var energyType = $('.toggle-option.active').data('mode') || 'energy';

            if (!reportFilterDate) {
                return;
            }

            clearTimeout(filterDateDebounceTimer);
            filterDateDebounceTimer = setTimeout(function () {
                LoadExecutiveDashboardCardInformation.init(1, energyType, reportFilterDate);
                PlantLiveEnergyMetrics.init(1, energyType, reportFilterDate);
            }, 400);
        });

        // Asset Performance has its own date picker, independent of the other
        // dashboard filters. Debounced the same way as #txtFilterData so
        // scrubbing through dates doesn't fire sp_GetAssetPerformance on every
        // intermediate value.
        var assetPerformanceDebounceTimer = null;
        $(document).on('change', '#txtAssetPerformanceDate', function () {
            var selectedDate = $(this).val();

            if (!selectedDate) {
                return;
            }

            clearTimeout(assetPerformanceDebounceTimer);
            assetPerformanceDebounceTimer = setTimeout(function () {
                AssetPerformance.init(selectedDate);
            }, 400);
        });

        $(function () {
            var today = formatDashboardDate(new Date());
            $('#txtAssetPerformanceDate').val(today);
            AssetPerformance.init(today);
        });

        function formatDashboardDate(date) {
            var year = date.getFullYear();
            var month = String(date.getMonth() + 1);
            var day = String(date.getDate());

            return year + '-' + (month.length === 1 ? '0' + month : month) + '-' +
                (day.length === 1 ? '0' + day : day);
        }
    </script>
</asp:Content>
