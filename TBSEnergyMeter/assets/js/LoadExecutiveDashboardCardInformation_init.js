var LoadExecutiveDashboardCardInformation = (function () {

    // Tracks the in-flight request so a fast run of date changes aborts the
    // stale one instead of leaving it to complete later and stomp a newer
    // response (and instead of leaving it running server-side for nothing).
    var pendingRequest = null;

    var loadDashboard = function (PlantID, EnergyType, ReportFilterDate) {

        if (pendingRequest) {
            pendingRequest.abort();
        }

        var thisRequest = $.ajax({
            type: "POST",
            url: "TBSEnergyMeterDashboard.asmx/LoadExecutiveDashboardCardInformation",
            data: JSON.stringify({
                PlantID: PlantID,
                EnergyType: EnergyType, ReportFilterDate: ReportFilterDate
            }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",

            success: function (response) {

                var data = response.d;

                console.log('data ' + response.d);

                if (typeof data === "string") {
                    data = JSON.parse(data);
                }

                bindExecutiveSummary(data, EnergyType);
            },

            error: function (xhr, status) {
                if (status === "abort") {
                    return;
                }
                console.log(xhr.responseText);
            },

            complete: function () {
                if (pendingRequest === thisRequest) {
                    pendingRequest = null;
                }
            }
        });

        pendingRequest = thisRequest;
    };

    // =========================
    // FORMAT HELPER
    // =========================
    function formatNumber(value) {
        return (value == null || value == undefined || isNaN(value))
            ? "0"
            : Number(value).toFixed(2);
    }

    function getDisplayValue(value, type, EnergyType) {

        value = Number(value || 0);
        var normalizedEnergyType = String(EnergyType || 'energy').toLowerCase();

        if (normalizedEnergyType == 'energy') {

            if (type == 'today') return formatNumber(value) + ' MWh';
            if (type == 'monthly') return formatNumber(value) + ' MWh';
            if (type == 'quarterly') return formatNumber(value) + ' MWh';
            if (type == 'yearly') return formatNumber(value) + ' GWh';
        }

        if (normalizedEnergyType == 'kvah') {
            return formatNumber(value) + ' KVAH';
        }

        if (normalizedEnergyType == 'cost') {

            if (type == 'today') return '₹ ' + value.toLocaleString('en-IN');
            if (type == 'monthly') return '₹ ' + formatNumber(value) + ' L';
            if (type == 'quarterly') return '₹ ' + formatNumber(value) + ' CR';
            if (type == 'yearly') return '₹ ' + formatNumber(value) + ' CR';
        }

        return formatNumber(value);
    }

    function getKvahValue(kwhValue, powerFactor) {
        var kwh = Number(kwhValue || 0);
        var pf = Number(powerFactor || 0);

        return pf > 0 ? kwh / pf : 0;
    }

    function bindConsumptionFactor(selector, value) {
        var factor = Number(value || 0);
        var directionClass = factor >= 0 ? 'up' : 'down';
        var iconClass = factor >= 0 ? 'fa-arrow-up' : 'fa-arrow-down';

        $(selector)
            .removeClass('up down')
            .addClass(directionClass)
            .html('<i class="fas ' + iconClass + '"></i>' + Math.abs(factor).toFixed(2) + '%');
    }

    // =========================
    // BIND UI
    // =========================
    function bindExecutiveSummary(data, EnergyType) {

        var d = data[0] || {};
        var normalizedEnergyType = String(EnergyType || 'energy').toLowerCase();
        var todayValue = normalizedEnergyType === 'kvah'
            ? getKvahValue(d.TodayEnergy, d.TodayPF) : d.TodayEnergy;
        var monthlyValue = normalizedEnergyType === 'kvah'
            ? getKvahValue(d.MonthlyEnergy, d.MonthlyPF) : d.MonthlyEnergy;
        var quarterlyValue = normalizedEnergyType === 'kvah'
            ? getKvahValue(d.QuarterlyEnergy, d.QuarterlyPF) : d.QuarterlyEnergy;
        var yearlyValue = normalizedEnergyType === 'kvah'
            ? getKvahValue(d.YearlyEnergy, d.YearlyPF) : d.YearlyEnergy;

        // =========================
        // TODAY
        // =========================
        $("#todayEnergy").html(getDisplayValue(todayValue, 'today', EnergyType));
        $("#todayKVAH").empty();
        $("#todayPF").html(formatNumber(d.TodayPF));
        $("#todayDemand").html(formatNumber(d.TodayDemand) + ' kW');
        bindConsumptionFactor('#todayConsumptionFactor', d.TodayConsumptionFactor);

        // =========================
        // MONTHLY
        // =========================
        $("#monthlyEnergy").html(getDisplayValue(monthlyValue, 'monthly', EnergyType));
        $("#monthlyKVAH").empty();
        $("#monthlyPF").html(formatNumber(d.MonthlyPF));
        $("#monthlyDemand").html(formatNumber(d.MonthlyDemand) + ' kW');
        bindConsumptionFactor('#monthlyConsumptionFactor', d.MonthlyConsumptionFactor);

        // =========================
        // QUARTERLY
        // =========================
        $("#quarterlyEnergy").html(getDisplayValue(quarterlyValue, 'quarterly', EnergyType));
        $("#quarterlyKVAH").empty();
        $("#quarterlyPF").html(formatNumber(d.QuarterlyPF));
        $("#quarterlyDemand").html(formatNumber(d.QuarterlyDemand) + ' kW');
        bindConsumptionFactor('#quarterlyConsumptionFactor', d.QuarterlyConsumptionFactor);

        // =========================
        // YEARLY
        // =========================
        $("#lblYearlyEnergy").html(
            getDisplayValue(yearlyValue, 'yearly', EnergyType)
        );
        $("#lblYearlyCost").empty();
        $("#lblYearlyValue1").html(formatNumber(d.YearlyPF));
        $("#lblYearlyValue2").html(formatNumber(d.YearlyDemand) + ' kW');
        bindConsumptionFactor('#yearlyConsumptionFactor', d.YearlyConsumptionFactor);

    }

    $(document).on('click', '.toggle-option', function () {
        var selectedMode = $(this).data('mode');
        var reportFilterDate = $('#txtFilterData').val();

        $('.toggle-option').removeClass('active');
        $(this).addClass('active');

        loadDashboard(1, selectedMode, reportFilterDate);
        PlantLiveEnergyMetrics.init(1, selectedMode, reportFilterDate);
    });

    return {
        init: loadDashboard
    };

})();