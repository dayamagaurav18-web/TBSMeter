<%@ Page Title="" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="EnergyFormulaMapping.aspx.cs" Inherits="EnergyFormulaMapping" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="Server">
    <style>
        .form-control
        {
            height: 38px;
            padding: 6px 12px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            font-size: 14px;
            background: #fff;
            color: #0f172a;
            outline: none;
            cursor: pointer;
        }
        .btn
        {
            display: flex;
            align-items: center;
            gap: 7px;
            padding: 9px 16px;
            border-radius: 8px;
            font-size: 12px;
            font-weight: 500;
            cursor: pointer;
            border: none;
            transition: all .2s;
            white-space: nowrap;
            height: 38px;
        }
    </style>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="Server">
    <div class="page-content">
        <div class="page active" id="page-shift">
            <div class="page-header">
                <div>
                    <div class="card-title">
                        Energy Formula Mapping</div>
                    <div class="card-subtitle">
                        Energy consumption analysis by production shifts
                    </div>
                </div>
            </div>
            <div class="cards-grid" style="padding: 20px; background: #fff; border-radius: 8px;">
                <!-- Formula Name -->
                <div class="form-group" style="margin-bottom: 15px;">
                    <label for="txtFormulaName" style="display: block; font-weight: bold;">
                        Formula Name:
                    </label>
                    <asp:TextBox ID="txtFormulaName" runat="server" placeholder="Enter formula name"
                        CssClass="form-control" Width="100%" />
                </div>
                <!-- Formula Definition -->
                <div class="form-group" style="margin-bottom: 15px;">
                    <label for="txtFormulaDefinition" style="display: block; font-weight: bold;">
                        Formula Definition:
                    </label>
                    <asp:TextBox ID="txtFormulaDefinition" runat="server" TextMode="MultiLine" Rows="3"
                        placeholder="Enter energy formula here" CssClass="form-control" Width="100%" />
                </div>
                <!-- Save Button -->
                <div class="form-group" style="margin-bottom: 15px;">
                    <label for="txtFormulaDefinition" style="display: block; font-weight: bold;">
                        &nbsp;
                    </label>
                    <asp:Button ID="btnSave" runat="server" Text="Save Mapping" CssClass="btn btn-primary btn-sm"
                        OnClick="btnSave_Click" />
                </div>
            </div>
            <div class="cards-grid" style="padding: 20px; background: #fff; border-radius: 8px;">
                <asp:GridView ID="grdEnergyFormulaMappingInformation" Style="width: 100%" runat="server"
                    AutoGenerateColumns="False" DataKeyNames="ID" OnRowEditing="grdEnergyFormulaMappingInformation_RowEditing"
                    OnRowUpdating="grdEnergyFormulaMappingInformation_RowUpdating" OnRowDeleting="grdEnergyFormulaMappingInformation_RowDeleting"
                    OnRowCancelingEdit="grdEnergyFormulaMappingInformation_RowCancelingEdit">
                    <Columns>
                        <asp:BoundField DataField="ID" HeaderText="ID" ReadOnly="True" />
                        <asp:BoundField DataField="FormulaName" HeaderText="Formula Name" />
                        <asp:BoundField DataField="FormulaDefinition" HeaderText="Formula Definition" />
                        <asp:BoundField DataField="Note" HeaderText="Note" />
                        <asp:BoundField DataField="CreatedDate" HeaderText="Created Date" ReadOnly="True" />
                        <asp:CommandField ShowEditButton="True" ShowDeleteButton="True" />
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>
<asp:Content ID="Content3" ContentPlaceHolderID="MainContaintEndassett" runat="Server">
</asp:Content>
