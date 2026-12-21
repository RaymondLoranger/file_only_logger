# FileOnly Logger

A simple logger that writes messages to log files only (not to the console).

Elixir's Logger Backends were abandoned in favor of Erlang's Logger handlers.

## Installation

Add `file_only_logger` to your list of dependencies in `mix.exs`:

```elixir
def deps do
  [
    {:file_only_logger, "~> 0.2"}
  ]
end
```

Logger configuration may but _does not have_ to be set via config files.
See files `config/config.exs` and `config/config_logger.exs` as an example
(including log file rotation).

In the absence of any manual configuration, the default handler (`:default`)
will automatically feature the following colors:

| _Level_  | _Color_       |
| :------- | :------------ |
| :debug   | :light_cyan   |
| :info    | :light_green  |
| :warning | :light_yellow |
| :error   | :light_red    |

Likewise without any manual configuration, the handlers below will automatically
be added and will log to their corresponding files:

| _Level_  | _Handler ID_     | _Log File_          |
| :------- | :--------------- | :------------------ |
| :debug   | :debug_handler   | "./log/debug.log"   |
| :info    | :info_handler    | "./log/info.log"    |
| :warning | :warning_handler | "./log/warning.log" |
| :error   | :error_handler   | "./log/error.log"   |

All of the files above will have a log rotation of 5 archives. For example,
active file "debug.log" may have 5 archives: "debug.log.0" up to "debug.log.4".

## Usage

Trying to log any message with severity less than the configured level will
simply cause the message to be ignored.

The configuration values for log level are:

- `:all` (default)
- `:none`
- [`level`](https://hexdocs.pm/logger/Logger.html#module-levels)

You may configure `:level` in `config/config.exs` or `config/runtime.exs`:

```elixir
import Config

config :file_only_logger, level: :info
```

#### Example

```elixir
defmodule Log do
  use File.Only.Logger

  warning :error_occurred, {reason, file, env} do
    """
    \n'error' occurred...
    • Reason => '#{:file.format_error(reason)}'
    • File => #{Path.expand(file) |> inspect() |> maybe_break(10)}
    #{from(env, __MODULE__)}\
    """
  end
end

defmodule Check do
  def log_warning(file) do
    Log.warning(:error_occurred, {:enoent, file, __ENV__})
  end
end

Check.log_warning(__ENV__.file)
Check.log_warning("generate-line-break")
# will respectively log these lines in the configured log file(s):

2026-11-04 06:45:40.754 [warning]
'error' occurred...
• Reason => 'no such file or directory'
• File => "c:/Users/Ray/Documents/ex_dev/projects/file_only_logger/iex"
• App: undefined
• Module: Log
• Function: Check.log_warning/1
• File: iex:4

2026-11-04 06:50:41.812 [warning]
'error' occurred...
• Reason => 'no such file or directory'
• File =>
  "c:/Users/Ray/Documents/ex_dev/projects/file_only_logger/generate-line-break"
• App: undefined
• Module: Log
• Function: Check.log_warning/1
• File: iex:4
```

#### Note

If you'd like to write a message to both the log files _and the console_,
simply change the macro to a function like so...

#### Example

```elixir
defmodule Log do
  use File.Only.Logger

  require Logger

  def warning(:error_occurred, {reason, file, env}) do
    Logger.warning("""
    \n'error' occurred...
    • Reason => '#{:file.format_error(reason)}'
    • File => #{Path.expand(file) |> inspect() |> maybe_break(10)}
    #{from(env, __MODULE__)}\
    """)
  end
end
```
