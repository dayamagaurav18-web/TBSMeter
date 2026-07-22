<%@ Page Title="" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="AdminConfiguration.aspx.cs" Inherits="AdminConfiguration" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="Server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
     <div class="page-content">
      <div class="page active" id="page-settings">
        <div class="page-header"><div><h1 class="page-title">Administration</h1></div></div>
        <div class="cards-grid">
          <div class="card span-4">
            <div class="settings-section">
              <div class="settings-title">Notifications</div>
              <div class="settings-row"><div><div class="settings-label">Peak Demand Alerts</div><div class="settings-desc">Notify when demand exceeds threshold</div></div><div class="toggle-switch active"></div></div>
              <div class="settings-row"><div><div class="settings-label">Maintenance Reminders</div><div class="settings-desc">Predictive maintenance notifications</div></div><div class="toggle-switch active"></div></div>
              <div class="settings-row"><div><div class="settings-label">Daily Reports</div><div class="settings-desc">Automated daily email reports</div></div><div class="toggle-switch"></div></div>
            </div>
            <div class="settings-section">
              <div class="settings-title">Thresholds</div>
              <div class="settings-row"><div><div class="settings-label">Contract Demand</div><div class="settings-desc">Maximum allowed demand (kW)</div></div><input type="number" value="3500" class="ds-input" style="width:110px;"></div>
              <div class="settings-row"><div><div class="settings-label">Alert Threshold</div><div class="settings-desc">Percentage of contract demand</div></div><input type="number" value="90" class="ds-input" style="width:110px;"></div>
              <div class="settings-row">
                <div>
                  <div class="settings-label">Target</div>
                  <div class="settings-desc">Monthly energy consumption target used on the Target vs Actual chart (kWh)</div>
                </div>
                <div style="display: flex; align-items: center; gap: 8px;">
                  <asp:TextBox ID="txtMonthlyTarget" runat="server" CssClass="ds-input" Style="width: 110px;" />
                  <asp:Button ID="btnSaveTarget" runat="server" Text="Save" CssClass="btn btn-primary" OnClick="btnSaveTarget_Click" />
                </div>
              </div>
              <asp:Label ID="lblTargetMessage" runat="server" Visible="false" Style="display: block; margin-top: 6px; font-size: 12px;" />
            </div>
            <div class="settings-section">
              <div class="settings-title">Data Source</div>
              <div class="settings-row">
                <div><div class="settings-label">Active Connection</div><div class="settings-desc" id="dsSettingsDesc">Demo simulation mode</div></div>
                <button class="btn btn-primary" onclick="openDsModal()"><i class="fas fa-plug"></i> Configure</button>
              </div>
            </div>
          </div>
        </div>
      </div>
      </div>
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContaintEndassett" runat="server">
    
</asp:Content>
