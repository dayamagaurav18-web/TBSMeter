<%@ Page Title="" Language="C#" MasterPageFile="~/Site.master" AutoEventWireup="true"
    CodeFile="Support.aspx.cs" Inherits="Support" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="Server">
    <style>
        /* Center the container on the screen */
        .page-content-centered {
            display: flex;
            justify-content: center;
            align-items: center;
            /*min-height: 90vh;*/ 
            padding: 2px !important;
            box-sizing: border-box;
            background-color: #f8fafc;
        }

        /* Style the support card into a sleek, attractive window matching the design */
        .support-modal-card {
            background: #ffffff;
            max-width: 680px; 
            width: 100%;
            border-radius: 8px; 
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05); 
            border: 1px solid #e2e8f0;
            overflow: hidden;
        }

        /* Header design */
        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 20px 24px;
            border-bottom: 1px solid #edf2f7;
        }

        .modal-header h1 {
            font-size: 18px;
            font-weight: 600;
            color: #163b78;
            margin: 0;
        }

        .close-btn {
            background: none;
            border: none;
            font-size: 20px;
            color: #94a3b8;
            cursor: pointer;
        }

        /* Form Body */
        .modal-body {
            padding: 24px;
        }

        /* Clean spacing for form components */
        .form-group {
            margin-bottom: 20px;
        }

        .form-row {
            display: flex;
            gap: 16px;
            margin-bottom: 20px;
        }

        .form-row .form-group {
            flex: 1;
            margin-bottom: 0;
        }

        .form-group label {
            display: block;
            font-weight: 500;
            margin-bottom: 6px;
            color: #163b78;
            font-size: 14px;
        }

        .form-group label .required-star {
            color: #dc2626;
            margin-left: 2px;
        }

        .ds-input {
            width: 100%;
            padding: 10px 14px;
            border: 1px solid #163b78;
            border-radius: 6px;
            box-sizing: border-box;
            font-size: 14px;
            color: #163b78;
            background-color: #fff;
            transition: border-color 0.2s, box-shadow 0.2s;
        }

        .ds-input:focus {
            outline: none;
            border-color: #0d9488;
            box-shadow: 0 0 0 3px rgba(13, 148, 136, 0.1);
        }

        /* Placeholder styling */
        .ds-input::placeholder {
            color: #94a3b8;
        }

        /* Dropdown custom styling hook */
        select.ds-input {
            appearance: none;
            background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' fill='none' viewBox='0 0 24 24' stroke='%2364748b'%3E%3Cpath stroke-linecap='round' stroke-linejoin='round' stroke-width='2' d='M19 9l-7 7-7-7'/%3E%3C/svg%3E");
            background-repeat: no-repeat;
            background-position: right 12px center;
            background-size: 16px;
            padding-right: 40px;
        }

        textarea.ds-input {
            min-height: 120px;
            resize: vertical;
        }

        /* Attachment Upload Zone */
        .upload-zone {
            border: 1px dashed #cbd5e1;
            border-radius: 6px;
            padding: 32px 20px;
            text-align: center;
            background-color: #fff;
            cursor: pointer;
            transition: background-color 0.2s;
        }

        .upload-zone:hover {
            background-color: #f8fafc;
        }

        .upload-icon {
            color: #0d9488;
            font-size: 28px;
            margin-bottom: 8px;
            display: inline-block;
        }

        .upload-text {
            font-size: 14px;
            color: #334155;
            font-weight: 500;
            margin-bottom: 4px;
        }

        .upload-subtext {
            font-size: 12px;
            color: #64748b;
        }

        /* Footer buttons layout */
        .modal-footer {
            display: flex;
            justify-content: center;
            gap: 12px;
            padding: 16px 24px;
            border-top: 1px solid #edf2f7;
            background-color: #fff;
        }

        .btn {
            padding: 10px 20px;
            border-radius: 6px;
            font-weight: 500;
            font-size: 14px;
            cursor: pointer;
            border: none;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: background-color 0.2s;
        }

        .btn-cancel {
            background-color: #64748b;
            color: #ffffff;
        }

        .btn-cancel:hover {
            background-color: #475569;
        }

        .btn-submit {
            background-color: #0ea5e9;
            color: #ffffff;
            font-weight: 600;
        }

        .btn-submit:hover {
            background-color: #0284c7;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="Server">
    <div class="page-content-centered">
        <div class="support-modal-card">
            <div class="modal-header">
                <h1>Create New Ticket</h1>
                <button type="button" class="close-btn">&times;</button>
            </div>
            
            <div class="modal-body">
                <div class="form-group">
                    <label for="subject">Subject<span class="required-star">*</span></label>
                    <input type="text" id="subject" class="ds-input" placeholder="Brief description of your issue" autocomplete="off">
                </div>
                
                <div class="form-row">
                   <div class="form-group">
    <label for="category">Category<span class="required-star">*</span></label>
    <select id="category" class="ds-input">
        <option value="" disabled selected>Select a category</option>
        <optgroup label="Energy & Power Quality Issues">
            <option value="power-quality">Power Quality & Power Factor Anomalies</option>
            <option value="shift-analytics">Shift Energy / BTU Data Desync</option>
        </optgroup>
        <optgroup label="Hardware & Telemetry">
            <option value="connectivity">Machine Connectivity / Data Dropout</option>
            <option value="hardware-malfunction">Physical Meter / Sensor Malfunction</option>
        </optgroup>
        <optgroup label="System Health & Reports">
            <option value="alerts-errors">Alerts & Events Trigger Failures</option>
            <option value="reporting-export">Reports & PDF/CSV Export Errors</option>
            <option value="account-access">Profile & Admin Permission Issues</option>
        </optgroup>
    </select>
</div>
                    
                    <div class="form-group">
                        <label for="priority">Priority<span class="required-star">*</span></label>
                        <select id="priority" class="ds-input">
                            <option value="" disabled selected>Select priority</option>
                            <option value="low">Low</option>
                            <option value="medium">Medium</option>
                            <option value="high">High</option>
                        </select>
                    </div>
                </div>
                
                <div class="form-group">
                    <label for="description">Description<span class="required-star">*</span></label>
                    <textarea id="description" class="ds-input" placeholder="Please provide as much detail as possible about your issue or request..."></textarea>
                </div>

                <div class="form-group">
                    <label>Attachments</label>
                    <div class="upload-zone" id="dropzone">
                        <div class="upload-icon">
                            <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"></path>
                                <polyline points="17 8 12 3 7 8"></polyline>
                                <line x1="12" y1="3" x2="12" y2="15"></line>
                            </svg>
                        </div>
                        <div class="upload-text">Drop files here or click to upload</div>
                        <div class="upload-subtext">Max file size: 10MB. Supported: JPG, PNG, PDF, DOC</div>
                    </div>
                </div>
            </div>

            <div class="modal-footer">
                
                <button type="submit" class="card-btn active">
                    Submit Ticket
                </button>
                <button type="button" class="card-btn">Cancel</button>
            </div>
        </div>
    </div>
</asp:Content>

<asp:Content ID="Content3" ContentPlaceHolderID="MainContaintEndassett" runat="Server">
</asp:Content>