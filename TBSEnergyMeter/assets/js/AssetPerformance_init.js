var AssetPerformance = (function () {

    // Tracks the in-flight request so a fast run of date changes aborts the
    // stale one instead of leaving it to complete later and stomp a newer
    // response (and instead of leaving it running server-side for nothing).
    var pendingRequest = null;

    function formatNumber(value, decimals) {
        var numberValue = Number(value);
        return isFinite(numberValue) ? numberValue.toFixed(decimals == null ? 2 : decimals) : (0).toFixed(decimals == null ? 2 : decimals);
    }

    function getMachineStatusBadge(status) {
        var isOn = String(status || '').toLowerCase() === 'on';

        if (isOn) {
            return '<span style="background-color:#d1fae5;color:#065f46;padding:4px 10px;border-radius:20px;font-weight:bold;font-size:11px;display:inline-flex;align-items:center;gap:4px;">' +
                '<span style="width:8px;height:8px;background-color:#10b981;border-radius:50%;display:inline-block;"></span> ON</span>';
        }

        return '<span style="background-color:#f1f5f9;color:#64748b;padding:4px 10px;border-radius:20px;font-weight:bold;font-size:11px;display:inline-flex;align-items:center;gap:4px;">' +
            '<span style="width:8px;height:8px;background-color:#94a3b8;border-radius:50%;display:inline-block;"></span> OFF</span>';
    }

    function getHealthBadge(health) {
        var normalized = String(health || '').toLowerCase();
        var color = '#ef4444';
        var background = '#fee2e2';
        var label = 'Critical';

        if (normalized === 'healthy') {
            color = '#065f46';
            background = '#d1fae5';
            label = 'Healthy';
        } else if (normalized === 'warning') {
            color = '#92400e';
            background = '#fef3c7';
            label = 'Warning';
        }

        return '<span style="background-color:' + background + ';color:' + color + ';padding:4px 10px;border-radius:20px;font-weight:bold;font-size:11px;">' + label + '</span>';
    }

    function bindAssetPerformance(list) {
        var tbody = $('#machineTable tbody');
        tbody.empty();

        if (!list || list.length === 0) {
            tbody.append('<tr><td colspan="8" style="text-align:center;color:#94a3b8;padding:20px;">No asset data available for the selected date.</td></tr>');
            return;
        }

        $.each(list, function (i, item) {
            var row = '<tr>' +
                '<td>' + getMachineStatusBadge(item.MachineStatus) + '</td>' +
                '<td>' + (item.MachineName || '') + '</td>' +
                '<td>' + (item.Department || '') + '</td>' +
                '<td>' + formatNumber(item.LiveKW) + ' kW</td>' +
                '<td>' + formatNumber(item.PowerFactor, 4) + '</td>' +
                '<td>' + formatNumber(item.TodayEnergy) + ' kWh</td>' +
                '<td>' + formatNumber(item.Utilization) + '%</td>' +
                '<td>' + getHealthBadge(item.HealthStatus) + '</td>' +
                '</tr>';

            tbody.append(row);
        });
    }

    var loadAssetPerformance = function (SelectedDate) {

        if (pendingRequest) {
            pendingRequest.abort();
        }

        var thisRequest = $.ajax({
            type: "POST",
            url: "TBSEnergyMeterDashboard.asmx/AssetPerformance",
            data: JSON.stringify({ SelectedDate: SelectedDate }),
            contentType: "application/json; charset=utf-8",
            dataType: "json",

            success: function (response) {
                var data = response.d;

                if (typeof data === "string") {
                    data = JSON.parse(data);
                }

                bindAssetPerformance(data);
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

    return {
        init: loadAssetPerformance
    };

})();
