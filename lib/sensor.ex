defmodule Sensor do
  defstruct power: 0, voltage: 0, current: 0
  defmodule SensorData do
    defstruct power: 0, voltage: 0, current: 0
  end

  def startSensor(vendor_pid, vendor_id, sensor_id) do
    spawn(fn -> sendMessage(vendor_pid, vendor_id, sensor_id, 1) end)
  end

  def sendMessage(vendor_pid, vendor_id, sensor_id, time_stamp) do
    current = :rand.uniform()
    power = :rand.uniform()
    voltage = :rand.uniform()
    val = %SensorData{current: current, power: power, voltage: voltage}
    send(vendor_pid, {:ping, sensor_id, vendor_id, time_stamp, val})
    :timer.sleep(1000)
    sendMessage(vendor_pid, vendor_id, sensor_id, time_stamp + 1)
  end
end
