import Sensor

defmodule Vendor do
  use Agent

  defmodule VendorData do
    defstruct sensor_id: nil, data: nil
  end

  def start_link(opts) do
    name = Keyword.get(opts, :name)
    Agent.start_link(fn -> %{} end, name: name)
  end

  def add_sensor_data(name, time_stamp, sensor_id, data) do
    Agent.update(name, fn state ->
      vendor_list = Map.get(state, time_stamp, [])
      updated_list = vendor_list ++ [%VendorData{sensor_id: sensor_id, data: data}]
      Map.put(state, time_stamp, updated_list)
    end)
  end

  def get_vendor_data(name, time_stamp) do
    Agent.get(name, fn state -> Map.get(state, time_stamp, []) end)
  end

  def remove_vendor_entry(name, time_stamp) do
    Agent.update(name, fn state -> Map.delete(state, time_stamp) end)
  end

  def start_vendors(vendors_count, sensors_count) do
    Enum.each(1..vendors_count, fn i ->
      spawn(fn ->
        {:ok, _pid} = Vendor.start_link(name: Integer.to_string(i) |> String.to_atom())
        start_vendor(i, sensors_count)
      end)
    end)
  end

  def start_vendor(vendor_id, sensors_count) do
    deploy_sensors(self(), vendor_id, sensors_count)
    listen_to_sensors()
  end

  def listen_to_sensors do
    receive do
      {:ping, sensor_id, vendor_id, time_stamp, data} ->
        # IO.puts("recieved message from sensor #{sensor_id} to vendor #{vendor_id} at time #{time_stamp} : #{data.power},#{data.current},#{data.voltage}")
        add_sensor_data(Integer.to_string(vendor_id) |> String.to_atom(), time_stamp, sensor_id, data)
        listen_to_sensors()
    end
  end

  def deploy_sensors(vendor_pid, vendor_id, n) do
    Enum.each(1..n, fn sensor_id ->
      Sensor.startSensor(vendor_pid, vendor_id, sensor_id)
    end)
  end
end
