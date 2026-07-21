<%@ Page Title="" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="Reports.aspx.cs" Inherits="Reports" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="Server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="Server">
  <div class="page-content">
    <div class="page active" id="page-reports">
        <div class="page-header">
            <div>
                <h1 class="page-title">Reports & Export</h1>
                <p class="page-subtitle">Download energy analytics, performance insights & compliance reports</p>
            </div>
        </div>

        <div class="report-grid">

            <div class="report-card">
                <div class="report-icon pdf">
                    <i class="fas fa-file-pdf"></i>
                </div>
                <a href="DailyEnergyConsumption.aspx" style="text-decoration:none; color:inherit;">
                    <div class="report-info">
                        <div class="report-name">Daily Energy Consumption</div>
                        <div class="report-desc">Day-wise energy usage summary with peak and off-peak analysis</div>
                    </div>
                </a>
                <button class="report-btn">
                    <i class="fas fa-download"></i>
                </button>
            </div>

            <div class="report-card">
                <div class="report-icon excel">
                    <i class="fas fa-file-excel"></i>
                </div>
                <a href="MonthlyEnergyConsumption.aspx" style="text-decoration:none; color:inherit;">
                    <div class="report-info">
                        <div class="report-name">Monthly Energy Consumption</div>
                        <div class="report-desc">Monthly trend analysis with comparison and growth insights</div>
                    </div>
                </a>
                <button class="report-btn">
                    <i class="fas fa-download"></i>
                </button>
            </div>

            <div class="report-card">
                <div class="report-icon pdf">
                    <i class="fas fa-file-pdf"></i>
                </div>
                <a href="CustomDateRangeEnergy.aspx" style="text-decoration:none; color:inherit;">
                    <div class="report-info">
                        <div class="report-name">Custom Date Range Energy</div>
                        <div class="report-desc">Flexible date-wise energy cost and consumption analytics</div>
                    </div>
                </a>
                <button class="report-btn">
                    <i class="fas fa-download"></i>
                </button>
            </div>

            <div class="report-card">
                <div class="report-icon excel">
                    <i class="fas fa-file-excel"></i>
                </div>
                <a href="MachineWisePerformance.aspx" style="text-decoration:none; color:inherit;">
                    <div class="report-info">
                        <div class="report-name">Machine Wise Performance</div>
                        <div class="report-desc">Equipment efficiency, load analysis & utilization report</div>
                    </div>
                </a>
                <button class="report-btn">
                    <i class="fas fa-download"></i>
                </button>
            </div>

            <div class="report-card">
                <div class="report-icon pdf">
                    <i class="fas fa-file-pdf"></i>
                </div>
                <a href="PowerQualityReport.aspx" style="text-decoration:none; color:inherit;">
                    <div class="report-info">
                        <div class="report-name">Power Quality</div>
                        <div class="report-desc">Voltage, current, harmonics & stability analysis</div>
                    </div>
                </a>
                <button class="report-btn">
                    <i class="fas fa-download"></i>
                </button>
            </div>

            <div class="report-card">
                <div class="report-icon excel">
                    <i class="fas fa-file-excel"></i>
                </div>
                <a href="BTUBlockReport.aspx" style="text-decoration:none; color:inherit;">
                    <div class="report-info">
                        <div class="report-name">BTU Block Report</div>
                        <div class="report-desc">Thermal energy (BTU) consumption and block-wise analysis</div>
                    </div>
                </a>
                <button class="report-btn">
                    <i class="fas fa-download"></i>
                </button>
            </div>

            <div class="report-card">
                <div class="report-icon excel">
                    <i class="fas fa-file-excel"></i>
                </div>
                <a href="ExecutiveSummary.aspx" style="text-decoration:none; color:inherit;">
                    <div class="report-info">
                        <div class="report-name">Executive Summary</div>
                        <div class="report-desc">High-level KPI dashboard for energy & sustainability overview</div>
                    </div>
                </a>
                <button class="report-btn">
                    <i class="fas fa-download"></i>
                </button>
            </div>

            <div class="report-card">
                <div class="report-icon excel">
                    <i class="fas fa-file-excel"></i>
                </div>
                <a href="AlertEventLogReport.aspx" style="text-decoration:none; color:inherit;">
                    <div class="report-info">
                        <div class="report-name">Alert & Event Log</div>
                        <div class="report-desc">System alerts, fault events & operational notifications history</div>
                    </div>
                </a>
                <button class="report-btn">
                    <i class="fas fa-download"></i>
                </button>
            </div>

        </div>
    </div>
</div>
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContaintEndassett" runat="Server">
</asp:Content>
