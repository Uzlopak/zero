#include "cli/connect.hpp"
#include "cli/connect_apps.hpp"
#include "cli/connect_http.hpp"
#include "cli/connect_json.hpp"
#include "core/status.hpp"
#include "serve/backend.hpp"

#include <algorithm>
#include <cerrno>
#include <chrono>
#include <cstdlib>
#include <ctime>
#include <filesystem>
#include <format>
#include <fstream>
#include <iostream>
#include <optional>
#include <string>
#include <sys/stat.h>
#include <vector>
#include <unistd.h>

namespace zero {
namespace {
using namespace zero::cli;

constexpr std::string_view usage =
    "usage: zero connect [app] [options]\n"
    "Show (or write) the setup for an app that talks to a running zero server.\n"
    "Apps: opencode, codex, claude-code (claude), cline, omp, pi, hermes, openclaw.\n"
    "\n"
    "  --url URL             the server address (default: the running server, else http://127.0.0.1:8080)\n"
    "  --key KEY             the API key (default: none)\n"
    "  --key-env NAME        read the key from this environment variable\n"
    "  --model NAME          the model name the server reports (default: from the running server, else zero-agent)\n"
    "  --context N           the context the server was started with (default: from the running server, else 32768)\n"
    "  --write               write the app's config file(s), after asking; an existing file is backed up first\n"
    "  --dry-run             with --write: preview what would be written or backed up without changing any file on disk\n"
    "  --if-unchanged        with --write: leave a file that already holds the rendered content alone\n"
    "  --yes                 do not ask before --write\n"
    "  --show-key            print the real key instead of a masked one\n"
    "  --check               send one prompt and one tool call to the running server and say if each worked\n"
    "  --output human|json   output format (default: human)\n";

struct Args {
  std::optional<std::string> app, url, key, key_env, model;
  std::optional<uint32_t> context;
  bool write = false, dry_run = false, if_unchanged = false, yes = false, show_key = false, check = false, help = false;
  std::string output = "human";
};

struct WriteResult {
  std::string path, backup, action, error;
  bool failed = false;
};

[[nodiscard]] Result<Args> parse_args(std::span<const std::string_view> arguments) {
  Args args;
  const auto once = [](std::optional<std::string>& slot, std::string_view value, std::string_view flag) -> Status {
    if (slot) return failure("expected one " + std::string(flag));
    slot = std::string(value);
    return {};
  };
  const auto set_bool = [](bool& slot, std::string_view flag) -> Status {
    if (slot) return failure("duplicate " + std::string(flag));
    slot = true;
    return {};
  };
  for (size_t i = 0; i < arguments.size(); ++i) {
    const auto arg = arguments[i];
    if (arg == "--help" || arg == "-h") {
      ZERO_CHECK(set_bool(args.help, "--help"));
    } else if (arg == "--write") {
      ZERO_CHECK(set_bool(args.write, arg));
    } else if (arg == "--dry-run") {
      ZERO_CHECK(set_bool(args.dry_run, arg));
    } else if (arg == "--if-unchanged") {
      ZERO_CHECK(set_bool(args.if_unchanged, arg));
    } else if (arg == "--yes") {
      ZERO_CHECK(set_bool(args.yes, arg));
    } else if (arg == "--show-key") {
      ZERO_CHECK(set_bool(args.show_key, arg));
    } else if (arg == "--check") {
      ZERO_CHECK(set_bool(args.check, arg));
    } else if (arg == "--url" || arg == "--key" || arg == "--key-env" || arg == "--model" || arg == "--context" || arg == "--output") {
      if (i + 1 >= arguments.size()) return failure("expected a value after " + std::string(arg));
      const auto value = arguments[++i];
      if (arg == "--url") ZERO_CHECK(once(args.url, value, arg));
      else if (arg == "--key") ZERO_CHECK(once(args.key, value, arg));
      else if (arg == "--key-env") ZERO_CHECK(once(args.key_env, value, arg));
      else if (arg == "--model") ZERO_CHECK(once(args.model, value, arg));
      else if (arg == "--output") {
        if (value != "human" && value != "json") return failure("--output must be human or json");
        args.output = std::string(value);
      } else {
        if (args.context) return failure("expected one --context");
        ZERO_ASSIGN(n, parse_number<uint32_t>(value, arg));
        if (!n) return failure("--context must be positive");
        args.context = n;
      }
    } else if (arg.starts_with('-')) {
      return failure("unknown option " + std::string(arg));
    } else {
      if (args.app) return failure("unexpected argument " + std::string(arg));
      args.app = std::string(arg);
    }
  }
  if (args.key_env && (args.key_env->empty() || args.key_env->find('=') != args.key_env->npos))
    return failure("--key-env needs an environment variable name");
  return args;
}

std::string lower_text(std::string_view text) {
  std::string out(text);
  for (auto& c : out) if (c >= 'A' && c <= 'Z') c = char(c - 'A' + 'a');
  return out;
}

std::string trim_lower(std::string text) {
  const auto is_space = [](char c) { return c == ' ' || c == '\t' || c == '\r' || c == '\n'; };
  while (!text.empty() && is_space(text.front())) text.erase(text.begin());
  while (!text.empty() && is_space(text.back())) text.pop_back();
  return lower_text(text);
}

Result<std::string> timestamp() {
  const auto now = std::time(nullptr);
  std::tm tm{};
  if (!localtime_r(&now, &tm)) return failure("cannot read the current time", ErrorCode::io);
  char text[32]{};
  if (!std::strftime(text, sizeof text, "%Y%m%d-%H%M%S", &tm)) return failure("cannot format the current time", ErrorCode::io);
  return std::string(text);
}

Result<WriteResult> write_file(const RenderedFile& file, const std::string& home, bool if_unchanged, bool dry_run) {
  namespace fs = std::filesystem;
  const auto path = expand_path(file.path, home);
  std::error_code ec;
  const bool existed = fs::is_regular_file(path, ec);
  std::string final_text = file.text;
  if (final_text.empty() || final_text.back() != '\n') final_text += '\n';
  bool merged = false;
  if (existed && file.merge && file.kind == "json") {
    std::ifstream input(path, std::ios::binary);
    if (input) {
      std::string old_text((std::istreambuf_iterator<char>(input)), std::istreambuf_iterator<char>());
      if (!input.bad()) {
        if (auto merged_text = merge_json_text(old_text, final_text); merged_text) {
          final_text = *merged_text;
          merged = true;
        }
      }
    }
  }
  if (existed && if_unchanged) {
    std::ifstream input(path, std::ios::binary);
    if (input) {
      std::string old_bytes((std::istreambuf_iterator<char>(input)), std::istreambuf_iterator<char>());
      if (!input.bad() && old_bytes == final_text) {
        if (!dry_run) chmod(path.c_str(), 0600);
        return WriteResult{path, "", "unchanged", "", false};
      }
    }
  }
  const auto action = existed ? (merged ? "merged" : "replaced") : "created";
  const auto dry_action = action == std::string_view("created") ? "would_create"
                        : action == std::string_view("merged") ? "would_merge" : "would_replace";
  std::string backup;
  if (existed) {
    ZERO_ASSIGN(stamp, timestamp());
    backup = path + ".zero-bak-" + stamp;
    for (uint32_t suffix = 1; fs::exists(backup, ec); ++suffix)
      backup = path + ".zero-bak-" + stamp + "-" + std::to_string(suffix);
  }
  if (dry_run) return WriteResult{path, backup, dry_action, "", false};
  const fs::path parent = fs::path(path).parent_path();
  if (!parent.empty()) {
    fs::create_directories(parent, ec);
    if (ec) return WriteResult{path, backup, "failed", ec.message(), true};
  }
  if (!backup.empty()) {
    fs::copy_file(path, backup, fs::copy_options::none, ec);
    if (ec) return WriteResult{path, "", "failed", "cannot back up " + path + ": " + ec.message(), true};
  }
  std::ofstream output(path, std::ios::binary | std::ios::trunc);
  if (!output) return WriteResult{path, backup, "failed", "cannot open " + path, true};
  output.write(final_text.data(), std::streamsize(final_text.size()));
  output.flush();
  if (!output) return WriteResult{path, backup, "failed", "cannot write " + path, true};
  chmod(path.c_str(), 0600);
  return WriteResult{path, backup, action, "", false};
}

std::string join_quoted(const std::vector<std::string>& values) {
  std::string out;
  for (size_t i = 0; i < values.size(); ++i) {
    if (i) out += ',';
    out += json_string(values[i]);
  }
  return out;
}

std::string write_results_json(const std::vector<WriteResult>& results) {
  std::string out = "[";
  for (size_t i = 0; i < results.size(); ++i) {
    if (i) out += ',';
    const auto& row = results[i];
    out += "{\"path\":" + json_string(row.path) + ",\"backup\":" +
        (row.backup.empty() ? std::string("null") : json_string(row.backup)) + ",\"action\":" + json_string(row.action);
    if (row.failed) out += ",\"error\":" + json_string(row.error);
    out += '}';
  }
  return out + "]";
}

struct CheckOutput {
  std::vector<CheckResult> checks;
  bool done = false;
  bool passed = true;
};

struct WriteOutput {
  std::vector<WriteResult> results;
  bool done = false;
  bool dry_run = false;
  std::string note;
};

void print_checks(const CheckOutput& output) {
  std::cout << "\nChecking: one prompt and one tool call, sent the way this app sends them (this can take a minute).\n";
  for (const auto& check : output.checks)
    std::cout << (check.ok ? "PASS " : "FAIL ") << check.name << ": " << check.detail
              << " (" << std::format("{:.0f}", check.seconds) << " s)\n";
}

void print_write_results(const WriteOutput& output) {
  for (const auto& row : output.results) {
    if (row.failed || row.action == "not_written") continue;
    std::string label = row.action;
    if (!label.empty()) label[0] = char(std::toupper(static_cast<unsigned char>(label[0])));
    for (size_t at = 0; (at = label.find('_', at)) != std::string::npos; ++at) label[at] = ' ';
    std::cout << label << ' ' << row.path;
    if (!row.backup.empty()) std::cout << " (backup: " << row.backup << ')';
    std::cout << '\n';
  }
  if (!output.note.empty()) std::cout << output.note << '\n';
}

std::string make_payload(const Harness& app, const ConnectTarget& target,
                         const std::vector<RenderedFile>& files,
                         const std::vector<std::pair<std::string, std::string>>& env,
                         const std::vector<std::string>& limits, bool show_key, bool detected,
                         const std::string& server_note, const CheckOutput& check_output,
                         const WriteOutput& write_output, int exit_code, const std::string& error_message) {
  const auto mask = [&](const std::string& text) { return show_key ? text : mask_key(text, target.key); };
  std::string payload = "{\"schema_version\":1,\"ok\":";
  payload += exit_code == 0 ? "true" : "false";
  payload += ",\"harness\":" + json_string(app.id) + ",\"title\":" + json_string(app.title) +
             ",\"speaks\":" + json_string(app.speaks) + ",\"status\":" + json_string(app.status) +
             ",\"vendor_tested\":" + json_string(app.tested);
  payload += ",\"files\":[";
  for (size_t i = 0; i < files.size(); ++i) {
    if (i) payload += ',';
    payload += "{\"path\":" + json_string(files[i].path) + ",\"kind\":" + json_string(files[i].kind) +
               ",\"merge\":" + (files[i].merge ? "true" : "false") + ",\"text\":" + json_string(mask(files[i].text)) + "}";
  }
  payload += "],\"env\":{";
  for (size_t i = 0; i < env.size(); ++i) {
    if (i) payload += ',';
    payload += json_string(env[i].first) + ":" + json_string(mask(env[i].second));
  }
  payload += "},\"limits\":[" + join_quoted(limits) + "]";
  payload += ",\"run\":" + json_string(app.run) + ",\"install\":" + json_string(app.install);
  payload += ",\"server\":{\"url\":" + json_string(target.url) + ",\"model\":" + json_string(target.model) +
             ",\"context\":" + std::to_string(target.context) + ",\"vision\":" + (target.vision ? "true" : "false") +
             ",\"detected\":" + (detected ? "true" : "false");
  if (!server_note.empty()) payload += ",\"note\":" + json_string(server_note);
  payload += "}";
  if (check_output.done) {
    payload += ",\"checked_server\":" + json_string(target.url) + ",\"checks\":[";
    for (size_t i = 0; i < check_output.checks.size(); ++i) {
      if (i) payload += ',';
      const auto& check = check_output.checks[i];
      payload += "{\"name\":" + json_string(check.name) + ",\"ok\":" + (check.ok ? "true" : "false") +
                 ",\"detail\":" + json_string(check.detail) + ",\"seconds\":" + std::format("{:.1f}", check.seconds) + "}";
    }
    payload += "]";
  }
  if (write_output.done) {
    payload += ",\"write\":{\"written\":" + write_results_json(write_output.results);
    if (write_output.dry_run) payload += ",\"dry_run\":true";
    if (!write_output.note.empty()) payload += ",\"note\":" + json_string(write_output.note);
    payload += "}";
  }
  if (exit_code != 0 && !error_message.empty())
    payload += ",\"error\":{\"code\":" + std::to_string(exit_code) + ",\"message\":" + json_string(error_message) + "}";
  return payload + "}";
}

int run_app(const Harness& app, const Args& args) {
  const bool machine = args.output == "json";
  ConnectTarget target;
  target.url = "http://127.0.0.1:8080";
  if (args.url) {
    auto root = server_root(*args.url);
    if (!root) {
      if (machine) {
        std::cout << "{\"schema_version\":1,\"ok\":false,\"error\":{\"code\":2,\"message\":" + json_string(root.error().message) + "}}\n";
        return 2;
      }
      std::cerr << "zero connect: " << root.error().message << '\n';
      return 2;
    }
    target.url = *root;
  }
  if (args.key) target.key = *args.key;
  else if (args.key_env) {
    if (const char* value = std::getenv(args.key_env->c_str())) target.key = value;
  }
  target.model = args.model.value_or("zero-agent");
  target.context = args.context.value_or(serve::default_serve_context);

  bool detected = false;
  std::string server_note;
  if (const auto info = query_server(target); info) {
    detected = true;
    if (!args.model) target.model = info->model;
    if (!args.context) target.context = info->context;
    target.vision = info->vision;
  } else {
    server_note = info.error().message;
  }
  const bool show_detection_note = !detected && (!args.url || server_note.find("requires an API key") != std::string::npos);
  if (!args.url && !detected && server_note.find("requires an API key") == std::string::npos)
    server_note = "No running Zero server was found, so this uses the default address.";

  const auto files = render_files(app, target);
  const auto env = render_env(app, target);
  const auto limits = render_limits(app, target);
  bool key_in_output = false;
  if (!target.key.empty()) {
    for (const auto& file : files)
      if (file.text.find(target.key) != std::string::npos) key_in_output = true;
    for (const auto& [name, value] : env)
      if (value.find(target.key) != std::string::npos) key_in_output = true;
  }

  if (!machine) {
    const auto mask = [&](const std::string& text) { return args.show_key ? text : mask_key(text, target.key); };
    std::cout << app.title << "  (" << app.speaks << "; " << app.status << ")\n";
    if (show_detection_note) std::cout << "[!] " << server_note << '\n';
    for (const auto& file : files) {
      const auto shown_text = mask(file.text);
      std::cout << "\nFile: " << file.path
                << (file.merge && file.kind == "json" ? "   (merged with the file if it exists)" : "") << '\n';
      size_t start = 0;
      while (start <= shown_text.size()) {
        const auto end = shown_text.find('\n', start);
        if (end == std::string::npos) {
          if (start < shown_text.size()) std::cout << "  " << shown_text.substr(start) << '\n';
          break;
        }
        std::cout << "  " << shown_text.substr(start, end - start) << '\n';
        start = end + 1;
      }
    }
    if (!env.empty()) {
      std::cout << "\nEnvironment:\n";
      for (const auto& [name, value] : env) std::cout << "  " << name << "=" << mask(value) << '\n';
    }
    if (key_in_output && !args.show_key)
      std::cout << "\nThe key is hidden here; add --show-key to print it.\n";
    if (!limits.empty()) {
      std::cout << "\nGood to know:\n";
      for (const auto& limit : limits) std::cout << "  - " << limit << '\n';
    }
    if (!app.install.empty()) std::cout << "\nInstall the app (if you have not): " << app.install << '\n';
    if (!app.run.empty()) std::cout << "Then run: " << app.run << '\n';
  }

  int exit_code = 0;
  std::string error_message;
  CheckOutput check_output;
  if (args.check) {
    check_output.checks = run_checks(app.wire, target);
    check_output.done = true;
    for (const auto& check : check_output.checks) check_output.passed = check_output.passed && check.ok;
    if (!machine) print_checks(check_output);
    if (!check_output.passed) {
      exit_code = 1;
      const bool reached = std::any_of(check_output.checks.begin(), check_output.checks.end(),
                                       [](const CheckResult& check) { return check.ok; });
      error_message = reached ? "The server answered, but the app's prompt or tool call did not work: "
                              : "The server could not be reached or did not answer the check: ";
      bool first = true;
      for (const auto& check : check_output.checks) {
        if (check.ok) continue;
        if (!first) error_message += "; ";
        first = false;
        error_message += check.name + ": " + check.detail;
      }
    }
  }

  WriteOutput write_output;
  const bool wants_write = args.write || args.dry_run;
  if (exit_code != 0 && wants_write && machine) {
    write_output.done = true;
    write_output.results.clear();
  }
  if (exit_code == 0 && wants_write) {
    bool proceed = args.yes || args.dry_run;
    if (!proceed) {
      if (!isatty(STDIN_FILENO)) {
        exit_code = 2;
        error_message = "--write asks first; run it in a terminal or add --yes.";
      } else {
        const std::string question = "\nWrite these files now? A file that exists is copied to a backup first. [y/N] ";
        if (machine) std::cerr << question;
        else std::cout << question << std::flush;
        std::string answer;
        std::getline(std::cin, answer);
        proceed = trim_lower(answer) == "y" || trim_lower(answer) == "yes";
        if (!proceed) {
          write_output.done = true;
          write_output.results.clear();
          write_output.note = "Nothing was written.";
        }
      }
    }
    if (exit_code == 0 && proceed) {
      const char* home = std::getenv("HOME");
      if (!home || !*home) {
        exit_code = 1;
        error_message = "HOME is not set";
        write_output.done = true;
      } else {
        write_output.done = true;
        write_output.dry_run = args.dry_run;
        for (size_t i = 0; i < files.size(); ++i) {
          auto result = write_file(files[i], home, args.if_unchanged, args.dry_run);
          if (!result || result->failed) {
            const auto path = expand_path(files[i].path, home);
            const auto detail = !result ? result.error().message : result->error;
            write_output.results.push_back(!result ? WriteResult{path, "", "failed", detail, true} : *result);
            exit_code = 1;
            error_message = "Could not write " + path + ": " + detail;
            for (size_t rest = i + 1; rest < files.size(); ++rest)
              write_output.results.push_back(
                  WriteResult{expand_path(files[rest].path, home), "", "not_written", "", false});
            break;
          }
          write_output.results.push_back(*result);
        }
      }
    }
    if (write_output.done && write_output.note.empty() && exit_code == 0 && args.dry_run)
      write_output.note = "Dry run: nothing was written.";
  }
  if (!machine && wants_write && write_output.done &&
      (exit_code == 0 || !write_output.results.empty() || !write_output.note.empty()))
    print_write_results(write_output);

  if (machine) {
    std::cout << make_payload(app, target, files, env, limits, args.show_key, detected, server_note, check_output,
                              write_output, exit_code, error_message)
              << '\n';
  } else if (exit_code != 0 && !error_message.empty() && !(args.check && check_output.done && !check_output.passed)) {
    std::cerr << "zero: " << error_message << '\n';
  }
  return exit_code;
}

int print_apps(bool machine) {
  if (machine) {
    std::string out = "{\"schema_version\":1,\"ok\":true,\"harnesses\":[";
    const auto& all = harnesses();
    for (size_t i = 0; i < all.size(); ++i) {
      if (i) out += ',';
      const auto& app = all[i];
      out += "{\"id\":" + json_string(app.id) + ",\"title\":" + json_string(app.title) + ",\"speaks\":" +
             json_string(app.speaks) + ",\"status\":" + json_string(app.status) + ",\"vendor_tested\":" +
             json_string(app.tested) + "}";
    }
    std::cout << out << "]}\n";
    return 0;
  }
  std::cout << std::left << std::format("{:<20}{:<22}{}\n", "App", "Works with", "Vendor tested");
  for (const auto& app : harnesses())
    std::cout << std::format("{:<20}{:<22}{}\n", app.id, app.speaks, app.status);
  std::cout << "\nVendor tested is the app version its maker tested the setup with, not a check of your server.\n";
  std::cout << "Check your server: zero connect opencode --check        Show one: zero connect opencode        Write it: zero connect opencode --write\n";
  std::cout << "Other apps: zero connect codex, claude-code (claude), cline, omp, pi, hermes, openclaw\n";
  return 0;
}

std::string closest_name(std::string_view input) {
  const auto distance = [](std::string_view a, std::string_view b) {
    std::vector<size_t> row(b.size() + 1);
    for (size_t j = 0; j <= b.size(); ++j) row[j] = j;
    for (size_t i = 1; i <= a.size(); ++i) {
      size_t previous = row[0];
      row[0] = i;
      for (size_t j = 1; j <= b.size(); ++j) {
        const size_t keep = row[j];
        row[j] = std::min({row[j] + 1, row[j - 1] + 1, previous + (a[i - 1] == b[j - 1] ? 0 : 1)});
        previous = keep;
      }
    }
    return row[b.size()];
  };
  const auto wanted = lower_text(input);
  std::string best;
  size_t best_distance = std::string::npos;
  const auto consider = [&](std::string_view candidate) {
    const auto d = distance(wanted, lower_text(candidate));
    if (d < best_distance) {
      best_distance = d;
      best = std::string(candidate);
    }
  };
  for (const auto& app : harnesses()) {
    consider(app.id);
    for (const auto alias : app.aliases) consider(alias);
  }
  if (best.empty() || best_distance > std::max<size_t>(2, wanted.size() / 3)) return {};
  return best;
}
}

Result<int> run_connect(std::span<const std::string_view> arguments) {
  ZERO_ASSIGN(args, parse_args(arguments));
  if (args.help) {
    std::cout << usage;
    return 0;
  }
  const bool machine = args.output == "json";
  if (!args.app) return print_apps(machine);
  const auto* app = find_harness(*args.app);
  if (!app) {
    std::string message = "There is no app called '" + *args.app + "'.";
    if (const auto near = closest_name(*args.app); !near.empty()) message += " Did you mean '" + near + "'?";
    message += " Apps: ";
    bool first = true;
    for (const auto& candidate : harnesses()) {
      if (!first) message += ", ";
      first = false;
      message += candidate.id;
    }
    message += '.';
    return failure(message);
  }
  return run_app(*app, args);
}
}
