var ShiftEnergyDashboard = (function () {

    var barChart = null;
    var donutChart = null;

    // =========================
    // LOAD DASHBOARD
    // =========================
    var loadDashboard = function (PlantID) {

        loadShiftChart(PlantID);

        loadMachineShiftConsumption();
    };

    // =========================
    // LOAD SHIFT CHART
    // =========================
    var loadShiftChart = function (PlantID) {

        $.ajax({

            type: "POST",

            url: "TBSEnergyMeterDashboard.asmx/GetShiftEnergyChart",

            data: JSON.stringify({
                PlantID: PlantID
            }),

            contentType: "application/json; charset=utf-8",

            dataType: "json",

            success: function (response) {

                var data = response.d;

                if (!data || data.length === 0)
                    return;

                var labels = [],
                    mArr = [],
                    aArr = [],
                    nArr = [];

                $.each(data, function (i, item) {

                    labels.push(item.DayName || "");

                    mArr.push(Number(item.Morning || 0));

                    aArr.push(Number(item.Afternoon || 0));

                    nArr.push(Number(item.Night || 0));
                });

                var lastM = mArr[mArr.length - 1];

                var lastA = aArr[aArr.length - 1];

                var lastN = nArr[nArr.length - 1];

                // =========================
                // UPDATE CARDS
                // =========================

                $('#morningEnergy')
                    .text(lastM.toLocaleString() + ' kWh');

                $('#afternoonEnergy')
                    .text(lastA.toLocaleString() + ' kWh');

                $('#nightEnergy')
                    .text(lastN.toLocaleString() + ' kWh');

                $('#morningAvg')
                    .text('Avg: ' + (lastM / 8).toFixed(2) + ' kWh/hr');

                $('#afternoonAvg')
                    .text('Avg: ' + (lastA / 8).toFixed(2) + ' kWh/hr');

                $('#nightAvg')
                    .text('Avg: ' + (lastN / 8).toFixed(2) + ' kWh/hr');

                // =========================
                // HIGHEST CONSUMER
                // =========================

                var totals = [

                    {
                        n: "Shift A",
                        v: mArr.reduce((a, b) => a + b, 0)
                    },

                    {
                        n: "Shift B",
                        v: aArr.reduce((a, b) => a + b, 0)
                    },

                    {
                        n: "Shift C",
                        v: nArr.reduce((a, b) => a + b, 0)
                    }
                ];

                totals.sort((a, b) => b.v - a.v);

                $('#highestConsumerName')
                    .text(totals[0].n);

                $('#highestConsumerValue')
                    .text(totals[0].v.toLocaleString() + ' kWh');

                // =========================
                // RENDER CHARTS
                // =========================

                renderBarChart(labels, mArr, aArr, nArr);

                renderDonutChart(lastM, lastA, lastN);
            },

            error: function (xhr) {

                console.log(xhr.responseText);
            }
        });
    };

    // =========================
    // LOAD MACHINE TABLE
    // =========================
    var loadMachineShiftConsumption = function () {

    $.ajax({

        type: "POST",

        url: "TBSEnergyMeterDashboard.asmx/GetMachineShiftConsumption",

        data: '{}',

        contentType: "application/json; charset=utf-8",

        dataType: "json",

        success: function (response) {

            var data = response.d;

            var tbody = $("#tblMachineShiftConsumption tbody");

            // =========================
            // DESTROY DATATABLE
            // =========================

            if ($.fn.DataTable.isDataTable('#tblMachineShiftConsumption')) {

                $('#tblMachineShiftConsumption')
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
                        <td colspan="7" class="text-center">
                            No Data Found
                        </td>
                    </tr>
                `);

                return;
            }

            // =========================
            // BIND ROWS
            // =========================

            $.each(data, function (i, item) {

                var statusClass =
                    item.Status === "ON"
                        ? "status-on"
                        : "status-off";

                var row = `

                    <tr>

                        <td>${item.MachineID}</td>

                        <td>${item.MachineType}</td>

                        <td>
                            ${Number(item.ShiftA_kWh).toLocaleString()}
                        </td>

                        <td>
                            ${Number(item.ShiftB_kWh).toLocaleString()}
                        </td>

                        <td>
                            ${Number(item.ShiftC_kWh).toLocaleString()}
                        </td>

                        <td>
                            ${Number(item.Total_kWh).toLocaleString()}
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

            $('#tblMachineShiftConsumption').DataTable({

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
                            'Machine Shift Consumption\n' +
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
                            'Report Name : Machine Shift Consumption\n' +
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
                                                Machine Shift Consumption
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
    // BAR CHART
    // =========================
    var renderBarChart = function (labels, m, a, n) {

        if (barChart)
            barChart.destroy();

        barChart = new Chart(

            document.getElementById('shiftChart')
                .getContext('2d'),

            {
                type: 'bar',

                data: {

                    labels: labels,

                    datasets: [

                        {
                            label: 'Shift A',

                            data: m,

                            backgroundColor: '#0FA67A',

                            borderRadius: 6,

                            barThickness: 20
                        },

                        {
                            label: 'Shift B',

                            data: a,

                            backgroundColor: '#F59E0B',

                            borderRadius: 6,

                            barThickness: 20
                        },

                        {
                            label: 'Shift C',

                            data: n,

                            backgroundColor: '#163B78',

                            borderRadius: 6,

                            barThickness: 20
                        }
                    ]
                },

                options: {
    responsive: true,
    maintainAspectRatio: false,
    scales: {
        x: {
            ticks: { color: '#012778' } // Add this
        },
        y: {
            beginAtZero: true,
            ticks: { color: '#012778' } // Add this
        }
    }
}
            });
    };

    // =========================
    // DONUT CHART
    // =========================
    var renderDonutChart = function (m, a, n) {

        if (donutChart)
            donutChart.destroy();

        donutChart = new Chart(

            document.getElementById('ShiftDistributionToday')
                .getContext('2d'),

            {
                type: 'doughnut',

                data: {

                    labels: [
                        'Shift A',
                        'Shift B',
                        'Shift C'
                    ],

                    datasets: [

                        {
                            data: [m, a, n],

                            backgroundColor: [
                                '#0FA67A',
                                '#F59E0B',
                                '#163B78'
                            ],

                            borderWidth: 0,

                            cutout: '70%'
                        }
                    ]
                },

                options: {

                    responsive: true,

                    maintainAspectRatio: false,
                    scales: {
        x: {
            ticks: { color: '#012778' } // Add this
        },
        y: {
            beginAtZero: true,
            ticks: { color: '#012778' } // Add this
        }
    },
                    plugins: {

                        legend: {

                            position: 'bottom',

                            labels: {

                                usePointStyle: true
                            }
                        }
                    }
                }
            });
    };

    // =========================
    // PUBLIC METHODS
    // =========================
    return {

        init: function (id) {

            loadDashboard(id);
        }
    };

})();

// =========================
// INITIALIZE
// =========================

$(document).ready(function () {

    ShiftEnergyDashboard.init(1);
});