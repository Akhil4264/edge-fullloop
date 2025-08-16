import Vendor
defmodule Electra do
  use Agent

  def start_queue(_opts) do
    Agent.start_link(fn -> [] end, name: __MODULE__)
  end

  def addToQueue(timestamp) do
    Agent.update(__MODULE__, fn state -> state ++ [timestamp] end)
  end

  def removeFromQueue(timestamp) do
    Agent.update(__MODULE__, fn state -> List.delete(state, timestamp) end)
  end

  def getallFromQueue do
    Agent.get(__MODULE__, fn state -> state end)
  end

  def pullDataFromVendor vendor_id, vendors_count,timestamp do
    venderdata = Vendor.get_vendor_data(vendor_id |> Integer.to_string() |> String.to_atom(),timestamp)
    length(venderdata) == vendors_count
  end

  def checkQueue(vendors_count) do
    timestamps = getallFromQueue()

    Enum.each(timestamps, fn ts ->
      spawn(fn ->
        retryTimeStamp(vendors_count, ts)
      end)
    end)
  end

  def retryTimeStamp vendors_count, ts do
    IO.puts("retrying for timestamp #{ts}")
    pulled = Enum.all?(1.. vendors_count, fn i ->
      pullDataFromVendor(i,vendors_count, ts)
    end)
    if pulled do
      removeFromQueue(ts)
    end
  end

  def pullDataFromVendors vendors_count, timestamp do
    checkQueue(vendors_count)
    :timer.sleep(1000)
    pulled = Enum.all?(1.. vendors_count, fn i ->
      pullDataFromVendor(i,vendors_count, timestamp)
    end)
    if !pulled do
      IO.puts("Data is not avalible for timestamp #{timestamp}")
      addToQueue(timestamp)
    else
      IO.puts("Data is pulled for timestamp #{timestamp}")
    end
    pullDataFromVendors(vendors_count,timestamp+1)
  end

  def startServer vendors_count, sensors_count do
      start_queue(%{})
      Vendor.start_vendors(vendors_count,sensors_count)
      # :timer.sleep(500)
      pullDataFromVendors(vendors_count,0)
  end
end


Electra.startServer(10,10)
