defmodule MidiTest.MixProject do
  use Mix.Project

  def project do
    [
      app: :midi_test,
      version: "0.1.0",
      elixir: "~> 1.18",
      start_permanent: false,
      deps: deps(),
      aliases: aliases(),
      erlc_paths: ["src"],
      erlc_options: [:debug_info]
    ]
  end

  def application do
    [extra_applications: [:logger]]
  end

  defp deps do
    [
      # Pinned to 0.7.5: 0.7.6 has a boot crash (mob_nif undef at step 1).
      {:mob,     "0.7.5"},
      {:mob_dev, "~> 0.6", only: :dev, runtime: false},
      # mob_midi (the BLE-MIDI plugin) isn't on Hex yet — pull it from GitHub.
      # It brings in mob_bluetooth ~> 0.3 (the BLE GATT-peripheral plugin) from Hex.
      {:mob_midi, github: "GenericJam/mob_midi"},
      {:ecto_sqlite3, "~> 0.18"},
      # Code quality — Credo + ex_slop (catches AI-generated patterns
      # like blanket rescue, narrator docs, redundant Enum chains, etc).
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:ex_slop, "~> 0.4.2", only: [:dev, :test], runtime: false}
    ]
  end

  # Shorthands for the common mob workflows — `mix deploy` is `mix mob.deploy`,
  # etc. Extra args pass through to the underlying task, so `mix deploy
  # --device <udid>` works as expected.
  defp aliases do
    [
      connect: ["mob.connect"],
      deploy: ["mob.deploy"],
      watch: ["mob.watch"],
      icon: ["mob.icon"],
      ios: ["mob.deploy --ios"],
      "ios.native": ["mob.deploy --native --ios"],
      android: ["mob.deploy --android"],
      "android.native": ["mob.deploy --native --android"]
    ]
  end
end
