package com.br.moveria.app

import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.plugin.common.EventChannel

class MainActivity : FlutterFragmentActivity(), EventChannel.StreamHandler,
    SensorEventListener {
    private var stepEvents: EventChannel.EventSink? = null
    private var sensorManager: SensorManager? = null
    private var stepSensor: Sensor? = null
    private var usesCumulativeCounter = false
    private var counterBaseline: Float? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.br.moveria.app/step_events",
        ).setStreamHandler(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        stepEvents = events
        sensorManager = getSystemService(SENSOR_SERVICE) as SensorManager
        val detector = sensorManager?.getDefaultSensor(Sensor.TYPE_STEP_DETECTOR)
        stepSensor = detector ?: sensorManager?.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)
        usesCumulativeCounter = detector == null && stepSensor?.type == Sensor.TYPE_STEP_COUNTER
        counterBaseline = null
        val registered = try {
            stepSensor?.let {
                sensorManager?.registerListener(this, it, SensorManager.SENSOR_DELAY_NORMAL)
            } ?: false
        } catch (_: SecurityException) {
            false
        }
        events?.success(mapOf("available" to registered))
    }

    override fun onCancel(arguments: Any?) {
        sensorManager?.unregisterListener(this)
        stepEvents = null
        stepSensor = null
        counterBaseline = null
    }

    override fun onSensorChanged(event: SensorEvent?) {
        val value = event?.values?.firstOrNull() ?: return
        val steps = if (usesCumulativeCounter) {
            val baseline = counterBaseline
            if (baseline == null) {
                counterBaseline = value
                return
            }
            (value - baseline).toInt()
        } else {
            value.toInt()
        }
        if (steps > 0) stepEvents?.success(mapOf("steps" to steps))
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit
}
