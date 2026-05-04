package dashboard

prometheusUID: "prometheus"

dashboard: {
	title:         "Node Monitoring Dashboard"
	timezone:      "browser"
	schemaVersion: 39
	version:       1
	refresh:       "5s"

	time: {
		from: "now-15m"
		to:   "now"
	}

	templating: {
		list: [
			{
				name:  "job"
				type:  "query"
				label: "job"
				datasource: {
					type: "prometheus"
					uid: prometheusUID
				}
				query:   "label_values(up, job)"
				refresh: 1
			},
			{
				name:       "instance"
				type:       "query"
				label:      "instance"
				datasource: {
					type: "prometheus"
					uid: prometheusUID
				}
				query:      "label_values(up{job=\"$job\"}, instance)"
				refresh:    1
				multi:      true
				includeAll: true
			},
		]
	}

	panels: [
		{
			id:    1
			type:  "stat"
			title: "Service Health"
			gridPos: {h: 8, w: 8, x: 0, y: 0}
			datasource: {type: "prometheus", uid: prometheusUID}
			targets: [{
				expr:         "up{job=\"$job\", instance=~\"$instance\"}"
				legendFormat: "{{instance}}"
				refId:        "A"
			}]
			options: {
				orientation: "horizontal"
				textMode:    "value_and_name"
				reduceOptions: {
					calcs: ["lastNotNull"]
				}
			}
			fieldConfig: defaults: {
				unit: "none"
				thresholds: {
					mode: "absolute"
					steps: [
						{color: "red", value: null},
						{color: "green", value: 1},
					]
				}
			}
		},

		{
			id:    2
			type:  "timeseries"
			title: "CPU Usage"
			gridPos: {h: 8, w: 8, x: 8, y: 0}
			datasource: {type: "prometheus", uid: prometheusUID}
			targets: [{
				expr:         "100 - avg by(instance) (rate(node_cpu_seconds_total{job=\"$job\", instance=~\"$instance\", mode=\"idle\"}[2m])) * 100"
				legendFormat: "{{instance}}"
				refId:        "A"
			}]
			fieldConfig: defaults: {
				unit: "percent"
				min:  0
				max:  100
				thresholds: {
					mode: "absolute"
					steps: [
						{color: "green", value: null},
						{color: "yellow", value: 60},
						{color: "red", value: 80},
					]
				}
			}
		},

		{
			id:    3
			type:  "timeseries"
			title: "Memory Usage"
			gridPos: {h: 8, w: 8, x: 16, y: 0}
			datasource: {type: "prometheus", uid: prometheusUID}
			targets: [{
				expr:         "100 * (1 - (node_memory_MemAvailable_bytes{job=\"$job\", instance=~\"$instance\"} / node_memory_MemTotal_bytes{job=\"$job\", instance=~\"$instance\"}))"
				legendFormat: "{{instance}}"
				refId:        "A"
			}]
			fieldConfig: defaults: {
				unit: "percent"
				min:  0
				max:  100
				thresholds: {
					mode: "absolute"
					steps: [
						{color: "green", value: null},
						{color: "yellow", value: 70},
						{color: "red", value: 85},
					]
				}
			}
		},

		{
			id:    4
			type:  "timeseries"
			title: "Disk Usage"
			gridPos: {h: 8, w: 24, x: 0, y: 8}
			datasource: {type: "prometheus", uid: prometheusUID}
			targets: [{
				expr:         "100 * (1 - (node_filesystem_avail_bytes{job=\"$job\", instance=~\"$instance\", mountpoint=\"/\", fstype!~\"tmpfs|overlay\"} / node_filesystem_size_bytes{job=\"$job\", instance=~\"$instance\", mountpoint=\"/\", fstype!~\"tmpfs|overlay\"}))"
				legendFormat: "{{instance}} - {{mountpoint}}"
				refId:        "A"
			}]
			fieldConfig: defaults: {
				unit: "percent"
				min:  0
				max:  100
				thresholds: {
					mode: "absolute"
					steps: [
						{color: "green", value: null},
						{color: "yellow", value: 70},
						{color: "red", value: 90},
					]
				}
			}
		},

		{
			id:    5
			type:  "timeseries"
			title: "Network Receive"
			gridPos: {h: 8, w: 12, x: 0, y: 16}
			datasource: {type: "prometheus", uid: prometheusUID}
			targets: [{
				expr:         "rate(node_network_receive_bytes_total{job=\"$job\", instance=~\"$instance\", device!=\"lo\"}[5m])"
				legendFormat: "{{instance}} - {{device}}"
				refId:        "A"
			}]
			fieldConfig: defaults: {
				unit: "Bps"
			}
		},

		{
			id:    6
			type:  "timeseries"
			title: "Network Transmit"
			gridPos: {h: 8, w: 12, x: 12, y: 16}
			datasource: {type: "prometheus", uid: prometheusUID}
			targets: [{
				expr:         "rate(node_network_transmit_bytes_total{job=\"$job\", instance=~\"$instance\", device!=\"lo\"}[5m])"
				legendFormat: "{{instance}} - {{device}}"
				refId:        "A"
			}]
			fieldConfig: defaults: {
				unit: "Bps"
			}
		},
	]
}