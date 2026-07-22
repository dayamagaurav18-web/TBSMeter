var ExecutiveDashboardDemandProfile = (function () {

    var loadCurveChart = null;
    var reportFilterDate = null;
    var compareMode = 'Today';

    var loadExecutiveDashboardDemandProfile = function () {

        if (!reportFilterDate) {
            return;
        }

        $.ajax({
            type: "POST",
            url: "TBSEnergyMeterDashboard.asmx/ExecutiveDashboardDemandProfile",
            data: JSON.stringify({
                ReportFilterDate: reportFilterDate,
                CompareMode: compareMode
            }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",

            success: function (response) {

                var data = response.d;

                if (typeof data === "string") {
                    data = JSON.parse(data);
                }

                bindLoadCurve(data);
            },

            error: function (xhr) {
                console.log(xhr.responseText);
            }
        });
    };

    function bindLoadCurve(list) {

        if (!list || list.length === 0) {
            return;
        }

        var labels = [];
        var currentValues = [];
        var comparisonValues = [];

        $.each(list, function (i, item) {

            labels.push(item.TimeLabel || "");
            currentValues.push(Number(item.DemandKW || 0));
            comparisonValues.push(Number(item.ComparisonDemandKW || 0));
        });

        if (loadCurveChart &&
            typeof loadCurveChart.destroy === "function") {

            loadCurveChart.destroy();
        }

        var canvas = document.getElementById("loadCurveChart");

        if (!canvas)
            return;

        loadCurveChart = new Chart(canvas, {

            type: 'line',

            data: {

                labels: labels,

                datasets: [
                    {
                        label: 'Selected day peak demand',

                        data: currentValues,

                        borderColor: '#2563eb',

                        backgroundColor: 'transparent',

                        fill: false,

                        tension: 0.4,

                        borderWidth: 3,

                        pointRadius: 4,

                        pointHoverRadius: 6
                    },
                    {
                        label: comparisonLabel(),

                        data: comparisonValues,

                        borderColor: '#f97316',

                        backgroundColor: 'transparent',

                        fill: false,

                        tension: 0.4,

                        borderWidth: 3,

                        borderDash: [6, 4],

                        pointRadius: 4,

                        pointHoverRadius: 6
                    }
                ]
            },

            options: {

                responsive: true,

                maintainAspectRatio: false,

                plugins: {

                    legend: {
                        display: true
                    },

                    tooltip: {

                        callbacks: {

                            label: function (context) {

                                return (
                                    context.parsed.y.toFixed(2)
                                    + ' kW'
                                );
                            }
                        }
                    }
                },

                scales: {

                    x: {

                        grid: {
                            display: false
                        },

                        ticks: {
                            color: '#012778'
                        }
                    },

                    y: {

                        beginAtZero: true,

                        grid: {
                            color: '#e5e7eb'
                        },

                        ticks: {

                            color: '#012778',

                            callback: function (value) {
                                return value + ' kW';
                            }
                        }
                    }
                }
            }
        });
    }

    function comparisonLabel() {

        if (compareMode === 'Week') {
            return 'Peak demand one week earlier';
        }

        if (compareMode === 'Month') {
            return 'Peak demand one month earlier';
        }

        return 'Peak demand previous day';
    }

    var init = function (selectedDate) {

        reportFilterDate = selectedDate;
        compareMode = 'Today';
        $('#demandProfileDate').val(selectedDate);
        $('#demandProfileModes .card-btn').removeClass('active');
        $('#demandProfileModes .card-btn[data-compare-mode="Today"]').addClass('active');
        loadExecutiveDashboardDemandProfile();
    };

    $(document).on('click', '#demandProfileModes .card-btn', function () {

        compareMode = $(this).data('compare-mode') || 'Today';
        $('#demandProfileModes .card-btn').removeClass('active');
        $(this).addClass('active');
        loadExecutiveDashboardDemandProfile();
    });

    $(document).on('change', '#demandProfileDate', function () {

        var selectedDate = $(this).val();

        if (!selectedDate) {
            return;
        }

        reportFilterDate = selectedDate;
        loadExecutiveDashboardDemandProfile();
    });

    return {

        init: init

    };

})();