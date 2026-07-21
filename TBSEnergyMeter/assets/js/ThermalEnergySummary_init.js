var ThermalEnergyDashboard = (function () {

    // =========================
    // LOAD DASHBOARD
    // =========================
    var loadDashboard = function () {

        loadThermalEnergySummary();
    };

    // =========================
    // LOAD THERMAL ENERGY SUMMARY
    // =========================
    var loadThermalEnergySummary = function () {

        $.ajax({

            type: "POST",

            url: "TBSEnergyMeterDashboard.asmx/GetThermalEnergySummary",

            data: '{}',

            contentType: "application/json; charset=utf-8",

            dataType: "json",

            success: function (response) {

                var data = response.d;

                var tbody = $("#tblThermalEnergySummary tbody");

                // =========================
                // DESTROY DATATABLE
                // =========================

                if ($.fn.DataTable.isDataTable('#tblThermalEnergySummary')) {

                    $('#tblThermalEnergySummary')
                        .DataTable()
                        .destroy();
                }

                tbody.empty();

                // =========================
                // NO DATA
                // =========================

                if (!data || data.length === 0) {

                    tbody.append(`
                        <tr>
                            <td colspan="8" class="text-center">
                                No Data Found
                            </td>
                        </tr>
                    `);

                    return;
                }

                // =========================
                // BIND TABLE
                // =========================

                $.each(data, function (i, item) {

                    var statusClass =
                        item.Status === "ACTIVE"
                            ? "status-on"
                            : "status-off";

                    var row = `

                        <tr>

                            <td>${item.BlockName}</td>

                            <td>
                                ${Number(item.BTU).toLocaleString()}
                            </td>

                            <td>
                                ${Number(item.FlowLMin).toLocaleString()}
                            </td>

                            <td>
                                ${Number(item.SupplyTemp).toFixed(1)} °C
                            </td>

                            <td>
                                ${Number(item.ReturnTemp).toFixed(1)} °C
                            </td>

                            <td>
                                ${Number(item.DeltaT).toFixed(1)} °C
                            </td>

                            <td>
                                ₹ ${Number(item.Cost).toLocaleString()}
                            </td>

                            <td>
                                <span class="${statusClass}">
                                    ${item.Status}
                                </span>
                            </td>

                        </tr>
                    `;

                    tbody.append(row);
                });

                // =========================
                // DATATABLE
                // =========================

                $('#tblThermalEnergySummary').DataTable({

                    destroy: true,

                    responsive: true,

                    paging: true,

                    pageLength: 10,

                    lengthMenu: [10, 25, 50, 100],

                    ordering: true,

                    searching: true,

                    dom: 'Bfrtip',

                    buttons: [

                        // =========================
                        // EXCEL
                        // =========================

                        {
                            extend: 'excelHtml5',

                            text: `
                                <img 
                                    src="assets/img/ExceIcon.png"
                                    class="dt-icon-btn"
                                />
                            `,

                            className: 'alert-btn',

                            title: 'Energy Monitoring System',

                            messageTop:
                                'Thermal Energy Summary\n' +
                                'Export Date : ' +
                                new Date().toLocaleString(),

                            customize: function (xlsx) {

                                var sheet =
                                    xlsx.xl.worksheets['sheet1.xml'];

                                $('row c', sheet).attr('s', '25');
                            }
                        },

                        // =========================
                        // CSV
                        // =========================

                        {
                            extend: 'csvHtml5',

                            text: `
                                <img 
                                    src="assets/img/CsvIcon.png"
                                    class="dt-icon-btn"
                                />
                            `,

                            className: 'alert-btn',

                            title: 'Energy Monitoring System',

                            messageTop:
                                '====================================\n' +
                                'ENERGY MONITORING SYSTEM\n' +
                                '====================================\n' +
                                'Report Name : Thermal Energy Summary\n' +
                                'Export Date : ' +
                                new Date().toLocaleString() + '\n' +
                                '====================================\n'
                        },

                        // =========================
                        // PRINT
                        // =========================

                        {
                            extend: 'print',

                            text: `
                                <img 
                                    src="assets/img/PrintIcon.png"
                                    class="dt-icon-btn"
                                />
                            `,

                            title: '',

                            className: 'alert-btn',

                            customize: function (win) {

                                var currentDate =
                                    new Date().toLocaleString();

                                $(win.document.body)
                                    .addClass('print-body');

                                $(win.document.body)
                                    .find('h1')
                                    .remove();

                                $(win.document.body).prepend(`

                                    <div class="print-header">

                                        <div class="print-header-left">

                                            <img 
                                                src="EMSImages/EMSLoGO.PNG"
                                                class="print-logo"
                                            />

                                            <div>

                                                <div class="print-title">
                                                    Energy Monitoring System
                                                </div>

                                                <div class="print-subtitle">
                                                    Thermal Energy Summary
                                                </div>

                                            </div>

                                        </div>

                                        <div class="print-date-block">

                                            <div>
                                                <b>Print Date :</b>
                                            </div>

                                            <div>
                                                ${currentDate}
                                            </div>

                                        </div>

                                    </div>
                                `);

                                $(win.document.body)
                                    .find('table')
                                    .addClass('print-table compact');

                                $(win.document.body).append(`

                                    <div class="print-footer">
                                        Generated by Energy Monitoring System
                                    </div>
                                `);
                            }
                        }
                    ]
                });
            },

            error: function (xhr) {

                console.log(xhr.responseText);
            }
        });
    };

    // =========================
    // PUBLIC METHODS
    // =========================

    return {

        init: function () {

            loadDashboard();
        }
    };

})();
