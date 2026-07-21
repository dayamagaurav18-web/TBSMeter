/* =========================================
   EXECUTIVE DASHBOARD
========================================= */

var ExecutiveDashboard = (function () {

    /* =========================================
       CHART VARIABLES
    ========================================== */

    var monthlyTrendChart = null;
    var deptChart = null;
    var loadCurveChart = null;
    var targetVsActualChart = null;
    var peakGauge = null;
    var pfGauge = null;

    /* =========================================
       COLORS
    ========================================== */

    const COLORS = {

        blue: '#2563eb',
        green: '#10b981',
        orange: '#f59e0b',
        purple: '#8b5cf6',
        red: '#ef4444',
        gray: '#94a3b8'

    };

    /* =========================================
       FORMAT NUMBER
    ========================================== */

    function formatNumber(value) {

        if (
            value == null ||
            value == undefined ||
            value == ""
        ) {
            return "0";
        }

        return Number(value).toLocaleString(
            'en-IN',
            {
                maximumFractionDigits: 2
            }
        );

    }


   /* =========================
      bind Target Vs Actual
    ========================== */
    function bindTargetVsActual(list) {
    if (!list || list.length === 0) {


        list = [

            {
                MonthName: "Jan",
                ActualValue: 1200,
                TargetValue: 1500
            },

            {
                MonthName: "Feb",
                ActualValue: 1800,
                TargetValue: 1700
            },

            {
                MonthName: "Mar",
                ActualValue: 2100,
                TargetValue: 2200
            },

            {
                MonthName: "Apr",
                ActualValue: 2600,
                TargetValue: 2400
            },

            {
                MonthName: "May",
                ActualValue: 2300,
                TargetValue: 2500
            },

            {
                MonthName: "Jun",
                ActualValue: 2800,
                TargetValue: 2700
            }

        ];
    }

    /* =========================
       ARRAYS
    ========================== */

    var labels = [];
    var actualData = [];
    var targetData = [];

    $.each(list, function (i, item) {

        labels.push(item.MonthName);

        actualData.push(
            parseFloat(item.ActualValue || 0)
        );

        targetData.push(
            parseFloat(item.TargetValue || 0)
        );

    });


    /* =========================
       CANVAS
    ========================== */

    var canvas =
        document.getElementById("targetVsActualChart");

    if (!canvas) {

        console.log("Canvas Not Found");
        return;
    }

    var ctx = canvas.getContext("2d");

    /* =========================
       DESTROY OLD CHART
    ========================== */

    if (targetVsActualChart != null) {

        targetVsActualChart.destroy();

        targetVsActualChart = null;
    }

    /* =========================
       CREATE CHART
    ========================== */

    targetVsActualChart = new Chart(ctx, {

        type: 'bar',

        data: {

            labels: labels,

            datasets: [

                {

                    label: 'Actual',

                    data: actualData,

                    backgroundColor: '#2563eb',

                    borderRadius: 8,

                    borderSkipped: false,

                    barThickness: 24
                },

                {

                    label: 'Target',

                    data: targetData,

                    backgroundColor: '#cbd5e1',

                    borderRadius: 8,

                    borderSkipped: false,

                    barThickness: 24
                }
            ]
        },

        options: {

            responsive: true,

            maintainAspectRatio: false,

            animation: {

                duration: 1200
            },

            plugins: {

                legend: {

                    position: 'top',

                    align: 'end',

                    labels: {

                        usePointStyle: true,

                        pointStyle: 'circle',

                        padding: 18,

                        color: '#1e293b',

                        font: {

                            size: 12,
                            weight: '600'
                        }
                    }
                },

                tooltip: {

                    backgroundColor: '#0f172a',

                    titleColor: '#ffffff',

                    bodyColor: '#ffffff',

                    padding: 12,

                    cornerRadius: 8,

                    callbacks: {

                        label: function (context) {

                            return (
                                context.dataset.label +
                                " : " +
                                formatNumber(context.raw)
                            );
                        }
                    }
                }
            },

            scales: {

                x: {

                    stacked: false,

                    grid: {

                        display: false
                    },

                    border: {

                        display: false
                    },

                    ticks: {

                        color: '#012778fa',

                        font: {

                            size: 11,
                            weight: '600'
                        }
                    }
                },

                y: {

                    beginAtZero: true,

                    grid: {

                        color: '#012778fa',

                        drawBorder: false
                    },

                    border: {

                        display: false
                    },

                    ticks: {

                        color: '#012778fa',

                        padding: 10,

                        font: {

                            size: 11
                        },

                        callback: function (value) {

                            return formatNumber(value);
                        }
                    }
                }
            }
        }
    });
}
    /* =========================================
       LOAD DASHBOARD
    ========================================== */

    var loadDashboard = function (PlantID,EngeryType) {

        $.ajax({

            type: "POST",

            url: "TBSEnergyMeterDashboard.asmx/ExecutiveDashboardLoad",

            data: JSON.stringify({
                PlantID: PlantID,EngeryType:EngeryType
            }),

            contentType: "application/json; charset=utf-8",

            dataType: "json",

            success: function (response) {

                var data = response.d;

                if (typeof data === "string") {

                    data = JSON.parse(data);

                }

                console.log("Dashboard Data :", data);

                /* SUMMARY */

                bindExecutiveSummary(data,EngeryType);

                /* CHARTS */

                bindMonthlyTrend(
                    data.lstMonthlyTrend
                );

                bindDepartmentChart(
                    data.lstDepartmentConsumption
                );

                bindLoadCurve(
                    data.lstEnergyLoadCurve
                );

                /* TABLE */

                bindMachineTable(
                    data.lstMachinePerformance
                );

                /* POWER QUALITY */

                bindPowerQuality(
                    data.lstPowerQuality
                );

                /* ESG */

                bindESGDashboard(data);

                /* GAUGES */

                bindGauges(data);
                bindTargetVsActual(data.lstTargetVsActual);
            },

            error: function (xhr) {

                console.log(xhr.responseText);

            }

        });

    };

    /* =========================================
       SUMMARY
    ========================================== */

function bindExecutiveSummary(data, EngeryType) {

    // =========================
    // FORMAT FUNCTION
    // =========================
    function getDisplayValue(value, type) {

        // ENERGY
        if (EngeryType == 'energy') {

            if (type == 'today') {
                return formatNumber(value) + ' kWh';
            }
            else if (type == 'monthly') {
                return formatNumber(value) + ' MWh';
            }
            else if (type == 'quarterly') {
                return formatNumber(value) + ' GWh';
            }
        }

        // KVAH
        else if (EngeryType == 'kvah') {

            return formatNumber(value) + ' KVAH';
        }

        // COST
        else if (EngeryType == 'Cost') {

            // TODAY
            if (type == 'today') {
                return '₹ ' + Number(value).toLocaleString('en-IN');
            }

            // MONTHLY => Lakh
            else if (type == 'monthly') {
                return '₹ ' + formatNumber(value) + ' L';
            }

            // QUARTERLY => Crore
            else if (type == 'quarterly') {
                return '₹ ' + formatNumber(value) + ' CR';
            }
        }

        return value;
    }

    // =========================
    // TODAY
    // =========================
    $("#todayEnergy").html(
        getDisplayValue(data.TodayEnergy, 'today')
    );

    $("#todayKVAH").html(
        getDisplayValue(data.TodayKVAH, 'today')
    );

    $("#todayPF").html(
        formatNumber(data.PowerFactor)
    );

    $("#todayDemand").html(
        formatNumber(data.PeakDemand)
    );

    // =========================
    // MONTHLY
    // =========================
    $("#monthlyEnergy").html(
        getDisplayValue(data.MonthlyEnergy, 'monthly')
    );

    $("#monthlyKVAH").html(
        getDisplayValue(data.MonthlyKVAH, 'monthly')
    );

    $("#monthlyPF").html(
        formatNumber(data.PowerFactor)
    );

    $("#monthlyDemand").html(
        formatNumber(data.PeakDemand)
    );

    // =========================
    // QUARTERLY
    // =========================
    $("#quarterlyEnergy").html(
        getDisplayValue(data.QuarterlyEnergy, 'quarterly')
    );

    $("#quarterlyKVAH").html(
        getDisplayValue(data.QuarterlyKVAH, 'quarterly')
    );

    $("#quarterlyPF").html(
        formatNumber(data.PowerFactor)
    );

    $("#quarterlyDemand").html(
        formatNumber(data.PeakDemand)
    );
}
    /* =========================================
       MONTHLY TREND CHART
    ========================================== */

    function bindMonthlyTrend(list) {
    if (!list || list.length == 0)
        return;

    var labels = [];
    var grid = [];

    $.each(list, function (i, item) {
        labels.push(item.MonthName); // Ensure these are your date labels (e.g., '04-29', '04-30')
        grid.push(item.GridValue);
    });

    if (monthlyTrendChart != null)
        monthlyTrendChart.destroy();

    monthlyTrendChart = new Chart(
        document.getElementById("monthlyTrendChart"),
        {
            type: 'line', // Changed from 'bar' to 'line'
            data: {
                labels: labels,
                datasets: [
                    {
                        label: 'Grid',
                        data: grid,
                        backgroundColor: 'rgba(30, 68, 136, 0.2)', // Light blue fill
                        borderColor: '#1e4488', // Dark blue line
                        borderWidth: 2,
                        fill: true, // Enables the filled area
                        tension: 0.4, // Creates the smooth curve
                        pointRadius: 0 // Hides the points on the line
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        display: false // Hide legend if it's not needed, based on image
                    }
                },
                scales: {
                    x: {
                        grid: {
                            display: true,
                            color: '#f0f0f0' // Subtle grid lines
                        },
            ticks: {
                color: '#012778' // Apply color to X-axis labels
            }
                    },
                    y: {
                        beginAtZero: false, // Adjusted to match your Y-axis start
                        grid: {
                            color: '#f0f0f0'
                        },
            ticks: {
                color: '#012778' // Apply color to Y-axis labels
            }
                    }
                }
            }
        });
}

    /* =========================================
       DEPARTMENT CHART
    ========================================== */

    function bindDepartmentChart(list) {

        if (!list || list.length == 0)
            return;

        var labels = [];
        var values = [];

        $.each(list, function (i, item) {

            labels.push(item.DepartmentName);

            values.push(item.EnergyValue);

        });

        if (deptChart != null)
            deptChart.destroy();

        deptChart = new Chart(
            document.getElementById("deptChart"),
            {

                type: 'bar',

                data: {

                    labels: labels,

                    datasets: [{

                        data: values,

                        backgroundColor: [
                            '#4169E1',
                            '#ef4444',
                            '#f4a300',
                            '#f4a300',
                            '#6b7280'
                        ],

                        borderRadius: 8,

                        barThickness: 24

                    }]

                },

                options: {

                    indexAxis: 'y',

                    responsive: true,

                    maintainAspectRatio: false,

                    plugins: {

                        legend: {
                            display: false
                        }

                    },
                    scales: {
        x: {
            ticks: {
                color: '#012778fa '  
            }
        },
        y: {
            ticks: {
                color: '#012778fa '  
            }
        }
    }

                }

            });

    }

    /* =========================================
       MACHINE TABLE
    ========================================== */

    var machineTableDT = null;

function bindMachineTable(list) {

    if (!list) return;

    /* =========================
       DESTROY OLD TABLE
    ========================== */

    if ($.fn.DataTable.isDataTable("#machineTable")) {
        $("#machineTable").DataTable().destroy();
    }

    $("#machineTable tbody").empty();

    /* =========================
       INIT DATATABLE
    ========================== */

    machineTableDT = $("#machineTable").DataTable({

        data: list,
         order: [[1, "asc"]],
        columns: [

            {
    data: "MachineStatus",
    render: function (data) {

        var status = (data || "").toLowerCase().trim();

        var statusClass = "online";

        // OFF
        if (status === "off")
            statusClass = "warning";

        // OFFLINE / STOPPED
        if (
            status === "offline" ||
            status === "stopped" ||
            status === "stop"
        ) {
            statusClass = "offline";
        }

        // ON / RUNNING
        if (
            status === "on" ||
            status === "running" ||
            status === "online"
        ) {
            statusClass = "online";
        }

        return `
            <span class="status-badge ${statusClass}">
                <span class="status-dot"></span>
                ${data}
            </span>
        `;
    }
},

            {
                data: "MachineName"
            },

            {
                data: "Department"
            },

            {
                data: "LiveKW",
                render: function (data) {
                    return `${formatNumber(data)} kW`;
                }
            },

            {
                data: "PowerFactor",
                render: function (data) {
                    return `${formatNumber(data)}`;
                }
            },
            {
                data: "TodayEnergy",
                render: function (data) {
                    return `${formatNumber(data)} kWh`;
                }
            },
            {
                data: "Utilization",
                render: function (data) {

                    var color = "green";

                    if (data < 50) color = "red";
                    else if (data < 80) color = "orange";

                    return `
                        <div class="progress-bar">
                            <div class="progress-fill ${color}" style="width:${data}%"></div>
                        </div>
                        ${data}%
                    `;
                }
            },

            {
    data: "HealthStatus",
    render: function (data) {

        var status = (data || "").toLowerCase().trim();

        var statusClass = "online";

        // ATTENTION / WARNING
        if (
            status === "attention" ||
            status === "warning"
        ) {
            statusClass = "warning";
        }

        // OFFLINE
        if (
            status === "offline" ||
            status === "critical"
        ) {
            statusClass = "offline";
        }

        // HEALTHY / EXCELLENT
        if (
            status === "healthy" ||
            status === "excellent"
        ) {
            statusClass = "online";
        }

        return `
            <span class="status-badge ${statusClass}">
                ${data}
            </span>
        `;
    }
}

            
        ],

        /* =========================
           FEATURES
        ========================== */

        paging: true,
        pageLength: 10,
        lengthMenu: [10, 25, 50, 100],

        ordering: true,
        searching: true,

        dom: 'Bfrtip',
     buttons: [

    /* =========================
       EXCEL
    ========================== */

    {
        extend: 'excelHtml5',

        text: `
            <img 
                src="assets/img/ExceIcon.png" 
                style="width:18px;height:18px;"
            />
        `,

        className: 'alert-btn',

        title: 'Energy Monitoring System',

        messageTop:
            'Asset Performance\n' +
            'Export Date : ' + new Date().toLocaleString(),

        customize: function (xlsx) {

            var sheet = xlsx.xl.worksheets['sheet1.xml'];

            $('row c', sheet).attr('s', '25');
        }
    },

    /* =========================
       CSV
    ========================== */

    {
        extend: 'csvHtml5',

        text: `
            <img 
                src="assets/img/CsvIcon.png" 
                style="width:18px;height:18px;"
            />
        `,

        className: 'alert-btn',

        title: 'Energy Monitoring System',

        messageTop:
            '====================================\n' +
            '      ENERGY MONITORING SYSTEM\n' +
            '====================================\n' +
            'Report Name : Asset Performance\n' +
            'Export Date : ' + new Date().toLocaleString() + '\n' +
            '====================================\n'
    },

    /* =========================
       PRINT
    ========================== */

    {
        extend: 'print',

        text: `
            <img 
                src="assets/img/PrintIcon.png" 
                style="width:18px;height:18px;"
            />
        `,

        title: '',

        className: 'alert-btn',

        customize: function (win) {

            var currentDate = new Date().toLocaleString();

            $(win.document.body).css({
                'font-size': '11px',
                'font-family': 'Segoe UI, sans-serif',
                'padding': '8px',
                'margin': '0',
                'color': '#0f172a'
            });

            $(win.document.body).find('h1').remove();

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

                        <img 
                            src='EMSImages/EMSLoGO.PNG'
                            style='height:60px;width:auto;'
                        />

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
                                Asset Performance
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

                        <div>
                            ${currentDate}
                        </div>
                    </div>

                </div>
            `);

            $(win.document.body).find('table')
                .addClass('compact')
                .css({
                    'font-size': '11px',
                    'width': '100%',
                    'border-collapse': 'collapse',
                    'margin-top': '5px'
                });

            $(win.document.body).find('table thead th').css({
                'background': '#0f172a',
                'color': '#ffffff',
                'padding': '8px 6px',
                'border': '1px solid #cbd5e1',
                'font-weight': '600',
                'text-align': 'left'
            });

            $(win.document.body).find('table tbody td').css({
                'padding': '6px',
                'border': '1px solid #e2e8f0',
                'color': '#1e293b'
            });

            $(win.document.body).find('table tbody tr:odd').css({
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
}
    /* =========================================
       POWER QUALITY
    ========================================== */

function bindPowerQuality(list) {
    if (!list || list.length === 0) return;
    const data = list[0];

    const metrics = [
    { label: "Voltage (V)", value: data.Voltage, theme: "theme-green", icon: "fas fa-bolt" },
    { label: "Current (A)", value: data.CurrentValue, theme: "theme-blue", icon: "fas fa-microchip" },
    { label: "Frequency (Hz)", value: data.FrequencyValue, theme: "theme-yellow", icon: "fas fa-wave-square" },
    { label: "Power Factor", value: data.PowerFactor, theme: "theme-red", icon: "fas fa-cog" },
    { label: "Active KW", value: data.ActivePower, theme: "theme-green", icon: "fas fa-battery-full" },
    { label: "KVAR", value: data.ReactivePower, theme: "theme-blue", icon: "fas fa-balance-scale" },
    { label: "KVA", value: data.ApparentPower, theme: "theme-yellow", icon: "fas fa-chart-line" }
];

    const html = metrics.map(item => `
    <div class="pq-tile ${item.theme}">
        <div class="card-icon">
            <i class="${item.icon}"></i>
        </div>
        <div class="pq-body">
            <span class="pq-label">${item.label}</span><br>
            <span class="pq-value">${formatNumber(item.value)}</span>
        </div>
    </div>
`).join('');

    $("#pqGrid").html(html);
}
    /* =========================================
       LOAD CURVE
    ========================================== */

    function bindLoadCurve(list) {

        if (!list || list.length == 0)
            return;

        var labels = [];
        var values = [];

        $.each(list, function (i, item) {

            labels.push(item.TimeLabel);

            values.push(item.DemandKW);

        });

        if (loadCurveChart != null)
            loadCurveChart.destroy();

        loadCurveChart =
            new Chart(
                document.getElementById("loadCurveChart"),
                {

                    type: 'line',

                    data: {

                        labels: labels,

                        datasets: [

                            {

                                label: 'Demand kW',

                                data: values,

                                borderColor: COLORS.blue,

                                backgroundColor:
                                    'rgba(37,99,235,0.12)',

                                fill: true,

                                tension: 0.4,

                                borderWidth: 3,

                                pointRadius: 4

                            }

                        ]

                    },

                    options: {

                        responsive: true,

                        maintainAspectRatio: false,
                        scales: {
        x: {
            ticks: {
                color: '#012778'
            }
        },
        y: {
            ticks: {
                color: '#012778'
            }
        }
    }

                    }

                });

    }

    /* =========================================
       ESG DASHBOARD
    ========================================== */

    function bindESGDashboard(data) {

        $("#carbonReduction")
            .html(
                formatNumber(
                    data.CarbonReduction
                ) + " tCO₂"
            );

        $("#renewableShare")
            .html(
                formatNumber(
                    data.RenewableShare
                ) + "%"
            );

        $("#esgRating")
            .html(
                data.ESGRating
            );

    }

    /* =========================================
       CREATE MODERN GAUGE
    ========================================== */

    function createGauge(
        renderTo,
        title,
        min,
        max,
        value,
        suffix,
        type
    ) {

        value = parseFloat(value);

        var percent =
            ((value / max) * 100).toFixed(1);

        var statusText = "";

        if (type == "pf") {

            if (value >= 0.98)
                statusText =
                    "Excellent Power Factor";

            else if (value >= 0.95)
                statusText =
                    "Good Power Factor";

            else if (value >= 0.90)
                statusText =
                    "Average Power Factor";

            else
                statusText =
                    "Poor Power Factor";

        }
        else {

            statusText =
                "Peak : " +
                percent +
                "% of Contract";

        }

        return Highcharts.chart(renderTo, {

            chart: {

                type: 'gauge',

                plotBackgroundColor: null,
                plotBackgroundImage: null,
                plotBorderWidth: 0,
                plotShadow: false,

                backgroundColor: 'transparent',

                height: 340

            },

            title: {
                text: null
            },

            credits: {
                enabled: false
            },

            pane: {

                startAngle: -90,
                endAngle: 89.9,

                background: null,

                center: ['50%', '78%'],

                size: '145%'

            },

            yAxis: {

                min: min,
                max: max,

                tickPixelInterval: 72,

                tickPosition: 'inside',

                tickColor: '#FFFFFF',

                tickLength: 18,

                tickWidth: 2,

                minorTickInterval: null,

                labels: {

                    distance: 25,

                    style: {

                        fontSize: '15px',
                        fontWeight: '600',
                        color: '#374151'

                    }

                },

                lineWidth: 0,
                plotBands: [
                    {
                        from: min,
                        to: max * 0.6,
                        color: '#57c22d',
                        thickness: 24,
                        borderRadius: '50%'
                    },
                    {
                        from: max * 0.6,
                        to: max * 0.8,
                        color: '#d7d700',
                        thickness: 24,
                        borderRadius: '50%'
                    },
                    {
                        from: max * 0.8,
                        to: max,
                        color: '#e25252',
                        thickness: 24,
                        borderRadius: '50%'
                    }
                ]
            },

            series: [{
                name: title,
                data: [value],
                tooltip: {
                    valueSuffix: ' ' + suffix
                },
                dataLabels: {
                    useHTML: true,
                    borderWidth: 0,
                    y: 35,
                    format:
                        '<div style="text-align:center;">' +
                        '<div style="font-size:42px;font-weight:700;color:#111827;">' +
                        '{y}' +
                        '<span style="font-size:18px;"> ' +
                                                suffix +
                        '</span>' +
                        '</div>' +
                        '<div style="margin-top:20px;font-size:14px;color:#6b7280;">' +
                        statusText +
                        '</div>' +
                        '</div>'
                },

                dial: {

                    radius: '82%',
                    backgroundColor: '#666',
                    baseWidth: 12,
                    baseLength: '0%',
                    rearLength: '0%'
                },

                pivot: {
                    backgroundColor: '#666',
                    radius: 8
                }

            }],

            exporting: {
                enabled: false
            }

        });

    }

   var peakGauge = null;
var pfGauge = null;

// Mock data initialization object
const initialData = {
    PeakDemand: 3241,
    PowerFactor: 0.98
};

function bindGauges(data) {
    if (peakGauge != null) peakGauge.destroy();
    if (pfGauge != null)  pfGauge.destroy();

    peakGauge = createGauge(
        'peakDemandGauge',
        '',
        0,
        3500,
        data.PeakDemand,
        'kW',
        'peak',
        400,   // balanced responsive width
        300    // balanced height
    );

    pfGauge = createGauge(
        'powerFactorGauge',
        '', // Added title text so it renders consistently
        0,
        1,
        data.PowerFactor,
        'PF',
        'pf',
        400,   // balanced responsive width
        300    // balanced height
    );
}

function createGauge(elementId, title, min, max, value, unit, type, width = 450, height = 280) {
    return Highcharts.chart(elementId, {
        chart: {
            type: 'gauge',
            backgroundColor: 'transparent',
            width: width,
            height: height,
            spacing: [10, 10, 10, 10]
        },
        title: {
            text: title,
            align: 'left',
            x: 5,
            y: 15,
            style: {
                color: '#012778', // FIXED: Changed from white (#f8fafc) to dark slate for light theme visibility
                fontSize: '18px',
                fontWeight: '700',
                fontFamily: 'system-ui, sans-serif'
            }
        },
        pane: {
            startAngle: -90,
            endAngle: 89.9,
            background: null,
            center: ['50%', '82%'], // Lower center anchor to optimize arc shape spacing
            size: '105%'
        },
        yAxis: {
            min: min,
            max: max,
            tickPixelInterval: 45,
            tickPosition: 'inside',
            tickLength: 6,
            tickWidth: 2,
            tickColor: '#012778', // Adjusted for light background
            minorTickLength: 0,
            
            labels: {
                distance: -26, 
                style: {
                    fontSize: '11px',
                    color: '#012778', 
                    fontWeight: '600'
                }
            },
            lineWidth: 0,
            plotBands: type === 'peak'
                ? [
                    { from: 0, to: 2000, color: '#10b981', thickness: 16 },    /* Vibrant Green */
                    { from: 2000, to: 2700, color: '#f59e0b', thickness: 16 },   /* Vibrant Yellow */
                    { from: 2700, to: 3500, color: '#ef4444', thickness: 16 }    /* Vibrant Red */
                ]
                : [
                    { from: 0, to: 0.8, color: '#ef4444', thickness: 16 },
                    { from: 0.8, to: 0.95, color: '#f59e0b', thickness: 16 },
                    { from: 0.95, to: 1, color: '#10b981', thickness: 16 }
                ]
        },
        series: [{
            name: title,
            data: [value],
            dataLabels: {
                borderWidth: 0,
                useHTML: true,
                y: 40, // Offsets the text reading cleanly below the center point
                style: {
                    textOutline: 'none'
                },
                format:
                    '<div style="text-align:center; color:#172033; font-size:28px; font-weight:800; font-family:system-ui;">' +
                    '<span>{y}</span>' +
                    '<span style="font-size:14px; font-weight:500; color:#94a3b8; margin-left:4px;">' + unit + '</span>' +
                    '</div>'
            },
            dial: {
                radius: '85%',
                backgroundColor: '#1e293b', // FIXED: Changed from #ffffff to dark slate so it's visible on white
                baseWidth: 4,               // Slightly wider base for better presence
                topWidth: 1,
                baseLength: '0%',
                rearLength: '0%'
            },
            pivot: {
                radius: 6,
                backgroundColor: '#1e293b',
                borderWidth: 3,
                borderColor: '#ffffff' // White framed axis wheel pin
            }
        }],
        credits: { enabled: false }
    });
}
    function startLiveUpdate(PlantID) {

        setInterval(function () {

            loadDashboard(PlantID);

        }, 30000);

    }
    var init = function (PlantID,EngeryType) {

        loadDashboard(PlantID,EngeryType);

        startLiveUpdate(PlantID,EngeryType);

    };
    return {

        init: init

    };

})();