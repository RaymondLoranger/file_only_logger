# Truncate log files before tests...
# NOTE: `File.rm/1` would break logging when file_check > 0.
for %{config: %{file: path}} <- :logger.get_handler_config() do
  File.write!(path, "")
end

ExUnit.start()
