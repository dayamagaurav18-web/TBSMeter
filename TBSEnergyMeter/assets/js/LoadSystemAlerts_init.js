var LoadSystemAlerts = (function () {

    var dataTable = null;

    /* =========================================================================
       1. DATATABLE FILTER
    ========================================================================= */

    $.fn.dataTable.ext.search.pop();

    $.fn.dataTable.ext.search.push(function (settings, data, dataIndex) {

        if (settings.nTable.id !== "alertsTable" &&
            !$(settings.nTable).hasClass('dataTable')) {

            return true;
        }

        var cellNode =
            settings.oInstance.api().cell(dataIndex, 0).node();

        var severityValue =
            cellNode ? $(cellNode).attr('data-search') : data[0];

        severityValue =
            severityValue ? severityValue.trim() : "";

        var checkedSeverities = [];

        $(".severity-chk:checked").each(function () {

            checkedSeverities.push($(this).val().trim());

        });

        if (checkedSeverities.length === 0) {

            return true;
        }

        return checkedSeverities.includes(severityValue);

    });

    /* =========================================================================
       2. UPDATE SEVERITY COUNTS
    ========================================================================= */

    var updateSeverityCounts = function (dataArray) {

        var counts = {

            "Investment": 0,
            "Solar": 0,
            "Optimization": 0,
            "Maintenance": 0,
            "Critical": 0

        };

        if (dataArray && dataArray.length > 0) {

            $.each(dataArray, function (i, item) {

                if (counts[item.Severity] !== undefined) {

                    counts[item.Severity]++;

                }

            });

        }

        $("#cnt-Investment").text(counts["Investment"]);
        $("#cnt-Solar").text(counts["Solar"]);
        $("#cnt-Optimization").text(counts["Optimization"]);
        $("#cnt-Maintenance").text(counts["Maintenance"]);
        $("#cnt-Critical").text(counts["Critical"]);

    };

    /* =========================================================================
       3. DATATABLE INITIALIZATION
    ========================================================================= */

    var initDataTable = function () {

        if ($.fn.DataTable.isDataTable("#alertsTable")) {

            $("#alertsTable").DataTable().destroy();

        }

        $("#customButtonsTarget").empty();

        dataTable = $("#alertsTable").DataTable({

            paging: true,
            searching: true,
            ordering: true,
            info: true,
            responsive: true,

            order: [[3, "desc"]],

            dom: 'ftp',

            buttons: [

                /* =========================
                   EXCEL EXPORT
                ========================= */

                {
                    extend: 'excelHtml5',

                    text:
                    `<img src="assets/img/ExceIcon.png"
                           style="width:18px;height:18px;" />`,

                    className: 'alert-btn',

                    title: 'Energy Monitoring System',

                    messageTop:
                    'Asset Performance\n' +
                    'Export Date : ' +
                    new Date().toLocaleString(),

                    customize: function (xlsx) {

                        var sheet =
                            xlsx.xl.worksheets['sheet1.xml'];

                        $('row c', sheet).attr('s', '25');

                    }
                },

                /* =========================
                   CSV EXPORT
                ========================= */

                {
                    extend: 'csvHtml5',

                    text:
                    `<img src="assets/img/CsvIcon.png"
                           style="width:18px;height:18px;" />`,

                    className: 'alert-btn',

                    title: 'Energy Monitoring System',

                    messageTop:
                    '====================================\n' +
                    ' ENERGY MONITORING SYSTEM\n' +
                    '====================================\n' +
                    'Report Name : Asset Performance\n' +
                    'Export Date : ' +
                    new Date().toLocaleString() +
                    '\n====================================\n'
                },

                /* =========================
                   PRINT EXPORT
                ========================= */

                {
                    extend: 'print',

                    text:
                    `<img src="assets/img/PrintIcon.png"
                           style="width:18px;height:18px;" />`,

                    title: '',

                    className: 'alert-btn',

                    exportOptions: {
                        orthogonal: 'export'
                    },

                    customize: function (win) {

                        var currentDate =
                            new Date().toLocaleString();

                        $(win.document.body).css({

                            'font-size': '11px',
                            'font-family': 'Segoe UI, sans-serif',
                            'padding': '8px',
                            'margin': '0',
                            'color': '#0f172a'

                        });

                        $(win.document.body)
                            .find('h1')
                            .remove();

                        $(win.document.body).prepend(`

                            <div style="
                                display:flex;
                                justify-content:space-between;
                                align-items:center;
                                border-bottom:2px solid #0f172a;
                                padding-bottom:8px;
                                margin-bottom:10px;
                            ">

                                <div style="
                                    display:flex;
                                    align-items:center;
                                    gap:12px;
                                ">

                                    <img src='EMSImages/EMSLoGO.PNG'
                                         style='height:60px;width:auto;' />

                                    <div>

                                        <div style="
                                            font-size:24px;
                                            font-weight:700;
                                            color:#0f172a;
                                            line-height:28px;
                                        ">
                                            Energy Monitoring System
                                        </div>

                                        <div style="
                                            color:#64748b;
                                            font-size:13px;
                                            margin-top:3px;
                                        ">
                                            System Alert Report
                                        </div>

                                    </div>

                                </div>

                                <div style="
                                    text-align:right;
                                    font-size:11px;
                                    color:#334155;
                                    line-height:18px;
                                ">

                                    <div>
                                        <b>Print Date :</b>
                                    </div>

                                    <div>${currentDate}</div>

                                </div>

                            </div>

                        `);

                        $(win.document.body)
                            .find('table')
                            .addClass('compact')
                            .css({

                                'font-size': '11px',
                                'width': '100%',
                                'border-collapse': 'collapse',
                                'margin-top': '5px'

                            });

                        $(win.document.body)
                            .find('table thead th')
                            .css({

                                'background': '#0f172a',
                                'color': '#ffffff',
                                'padding': '8px 6px',
                                'border': '1px solid #cbd5e1',
                                'font-weight': '600',
                                'text-align': 'left'

                            });

                        $(win.document.body)
                            .find('table tbody td')
                            .css({

                                'padding': '6px',
                                'border': '1px solid #e2e8f0',
                                'color': '#1e293b'

                            });

                        $(win.document.body)
                            .find('table tbody tr:odd')
                            .css({

                                'background-color': '#f8fafc'

                            });

                        $(win.document.body).append(`

                            <div style="
                                margin-top:12px;
                                text-align:center;
                                font-size:10px;
                                color:#64748b;
                                border-top:1px solid #cbd5e1;
                                padding-top:6px;
                            ">
                                Generated by Energy Monitoring System
                            </div>

                        `);

                    }
                }

            ]

        });

        dataTable
            .buttons()
            .container()
            .appendTo("#customButtonsTarget");

    };

    /* =========================================================================
       4. LOAD ALERTS DATA
    ========================================================================= */

    var initLoadSystemAlerts = function (PlantID) {

        var container = $("#alertsBody");

        $.ajax({

            type: "POST",

            url:
            "TBSEnergyMeterDashboard.asmx/GetSystemAlerts",

            data: JSON.stringify({

                PlantID: PlantID

            }),

            contentType:
            "application/json; charset=utf-8",

            dataType: "json",

            success: function (response) {

                container.empty();

                var alertsData = response.d || [];

                updateSeverityCounts(alertsData);

                if (alertsData.length === 0) {

                    container.html(`

                        <tr>

                            <td colspan="5"
                                style="
                                    text-align:center;
                                    padding:40px;
                                    color:#94a3b8;
                                ">

                                No Alerts Found

                            </td>

                        </tr>

                    `);

                    initDataTable();

                    return;
                }

                var html = '';

                $.each(alertsData, function (i, item) {

                    /* =========================
                       ACTION BUTTON
                    ========================= */

                    var actionHtml =
                    item.ActionType == "Acknowledge"

                    ? `
                        <input
                            type="button"

                            value="✓ Acknowledge"

                            class="alert-btn acknowledge-btn"

                            style="
                                background:#eff6ff;
                                color:#2563eb;
                                padding:5px 12px;
                                border-radius:5px;
                                font-weight:600;
                                border:none;
                                cursor:pointer;
                            "
                        />
                      `

                    : `
                        <span class="alert-logged">

                            <i class="fas fa-check-circle"></i>

                            Logged

                        </span>
                      `;

                    html += `

                    <tr class="alert-row">

                        <td data-search="${item.Severity}">

                            <span class="severity-badge"

                                style="
                                    background:${item.SeverityBg};
                                    color:${item.SeverityColor};
                                ">

                                <i class="${item.SeverityIcon}"></i>

                                ${item.Severity}

                            </span>

                        </td>

                        <td>

                            <div class="alert-title">
                                ${item.AlertTitle}
                            </div>

                            <div class="alert-desc">
                                ${item.AlertDescription}
                            </div>

                        </td>

                        <td>
                            ${item.ImpactText}
                        </td>

                        <td style="
                            color:#475569;
                            font-weight:500;
                        ">
                            ${item.CreatedDate}
                        </td>

                        <td style="text-align:right;">

                            ${actionHtml}

                        </td>

                    </tr>

                    `;

                });

                container.html(html);

                initDataTable();

            },

            error: function () {

                console.error(
                    "Error loading alerts from backend."
                );

            }

        });

    };

    /* =========================================================================
       5. FILTER CHECKBOX CHANGE
    ========================================================================= */

    $(document).on("change", ".severity-chk", function () {

        if (dataTable) {

            dataTable.draw();

        }

    });

    /* =========================================================================
       6. ACKNOWLEDGE BUTTON CLICK
    ========================================================================= */

    $(document).on("click", ".acknowledge-btn", function () {

        var currentButton = $(this);

        Swal.fire({

            title: 'Are you sure?',

            text:
            "Do you want to acknowledge this alert?",

            icon: 'warning',

            showCancelButton: true,

            confirmButtonColor: '#2563eb',

            cancelButtonColor: '#d33',

            confirmButtonText: 'Yes, Acknowledge',

            cancelButtonText: 'No'

        }).then((result) => {

            /* =========================
               YES CLICK
            ========================= */

            if (result.isConfirmed) {

                currentButton.replaceWith(`

                    <span class="alert-logged"

                          style="
                            color:#16a34a;
                            font-weight:600;
                          ">

                        <i class="fas fa-check-circle"></i>

                        Logged

                    </span>

                `);

                Swal.fire({

                    title: 'Acknowledged!',

                    text:
                    'Alert acknowledged successfully.',

                    icon: 'success',

                    timer: 2000,

                    showConfirmButton: false

                });

            }

            /* =========================
               NO CLICK
            ========================= */

            else {

                Swal.close();

            }

        });

    });

    /* =========================================================================
       RETURN MODULE
    ========================================================================= */

    return {

        init: function (PlantID) {

            initLoadSystemAlerts(PlantID);

        }

    };

})();