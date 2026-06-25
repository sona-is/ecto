defmodule CustomPermalink do
  def type, do: :id

  def cast(string) when is_binary(string) do
    case Integer.parse(string) do
      {int, _} -> {:ok, int}
      :error   -> :error
    end
  end

  def cast(integer) when is_integer(integer), do: {:ok, integer}
  def cast(_), do: :error

  def load(integer) when is_integer(integer), do: {:ok, integer}
  def dump(integer) when is_integer(integer), do: {:ok, integer}
end

defmodule PrefixedString do
  use Ecto.Type
  def type(), do: :string
  def cast(string), do: {:ok, string}
  def load(string), do: {:ok, "PREFIX-" <> string}
  def dump("PREFIX-" <> string), do: {:ok, string}
  def dump(_string), do: :error
  def embed_as(_), do: :dump
end

defmodule WrappedInteger do
  use Ecto.Type
  def type(), do: :integer
  def cast(integer), do: {:ok, {:int, integer}}
  def load(integer), do: {:ok, {:int, integer}}
  def dump({:int, integer}), do: {:ok, integer}
end

defmodule ParameterizedPrefixedString do
  use Ecto.ParameterizedType
  def init(opts), do: Enum.into(opts, %{})
  def type(_), do: :string

  def cast(data, %{prefix: prefix}) do
    if String.starts_with?(data, [prefix <> "-"]) do
      {:ok, data}
    else
      {:ok, prefix <> "-" <> data}
    end
  end

  def load(string, _, %{prefix: prefix}), do: {:ok, prefix <> "-" <> string}
  def dump(nil, _, _), do: {:ok, nil}
  def dump(data, _, %{prefix: _prefix}), do: {:ok, data |> String.split("-") |> List.last()}
  def embed_as(_, _), do: :dump
end

# A custom type that defines its own autogenerate/0 but reports a :binary_id base type.
# Such a type would have its autogenerate callback silently ignored if used with
# `autogenerate: true`, because Ecto generates :binary_id keys through the adapter.
defmodule AutogenerateBinaryId do
  use Ecto.Type
  def type(), do: :binary_id
  def cast(string), do: {:ok, string}
  def load(string), do: {:ok, string}
  def dump(string), do: {:ok, string}
  def autogenerate(), do: "00000000-0000-0000-0000-000000000000"
end

# A parameterized type that defines its own autogenerate/1 and, like Uniq.UUID,
# resolves to :binary (a non-ID type) by default but to :binary_id when a
# `type: :binary_id` option is given. The latter is the footgun: the type's own
# autogenerate would be silently bypassed in favour of adapter generation.
defmodule ParameterizedAutogenerate do
  use Ecto.ParameterizedType
  def init(opts), do: Enum.into(opts, %{})
  def type(%{type: type}), do: type
  def type(_), do: :binary
  def cast(data, _), do: {:ok, data}
  def load(data, _, _), do: {:ok, data}
  def dump(data, _, _), do: {:ok, data}
  def autogenerate(_), do: "11111111-1111-1111-1111-111111111111"
end
