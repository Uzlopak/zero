#include "ze/zebin_info.hpp"
#include "ze/zebin_section.hpp"
#include "core/yaml.hpp"
#include <charconv>

namespace zero {
namespace {
ryml::ConstNodeRef child(ryml::ConstNodeRef parent, ryml::csubstr key) {
  return parent.readable() && parent.is_map() ? parent.find_child(key) : ryml::ConstNodeRef{};
}
}

uint32_t zebin_grf_count(std::string_view binary, std::string_view kernel) {
  const auto section=zebin_ze_info(binary);
  if (!section) return 0;
  const auto tree=parse_yaml(*section);
  if (!tree) return 0;
  auto root=tree->crootref();
  if (root.is_stream()) {
    if (root.num_children()!=1) return 0;
    root=root.first_child();
  }
  const auto kernels=child(root,"kernels");
  if (!kernels.readable() || !kernels.is_seq()) return 0;
  for (const auto entry : kernels.children()) {
    const auto name=child(entry,"name");
    if (!name.readable() || !name.has_val() || name.is_val_ref() ||
        name.val()!=ryml::csubstr(kernel.data(),kernel.size())) continue;
    const auto count=child(child(entry,"execution_env"),"grf_count");
    if (!count.readable() || !count.has_val() || count.is_val_ref() || count.val().empty()) return 0;
    const auto scalar=count.val();
    uint32_t value=0;
    const auto [end,error]=std::from_chars(scalar.str,scalar.str+scalar.len,value);
    return error==std::errc{} && end==scalar.str+scalar.len ? value : 0;
  }
  return 0;
}
}
