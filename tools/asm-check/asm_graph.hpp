#pragma once
#include "core/status.hpp"
#include <cstdint>
#include <map>
#include <set>
#include <string>
#include <vector>

namespace zero {
// Expressions over register bytes, of one program or two, and which of them have one value.
enum class AsmNodeKind : uint8_t {
  op,       // its name and the values of its inputs make its value
  phi,      // one input for each way into a block; one value if every way brings it
  either,   // the last two inputs are two values for one byte: equal ones need no choice
  maximum,  // the larger or smaller of two elements; a maximum of maxima is one maximum of all their elements
};
// An element is an op named `element` or `element|abs` over its bytes, and byte k of a maximum an op `byte|k` over it.
struct AsmNode { AsmNodeKind kind=AsmNodeKind::op; uint32_t name=0; size_t line=0; std::vector<uint32_t> in; };

class AsmGraph {
 public:
  [[nodiscard]] uint32_t add(AsmNodeKind kind, const std::string& name, std::vector<uint32_t> in, size_t line);
  void extend(uint32_t node, uint32_t input) { nodes_[node].in.push_back(input); }
  [[nodiscard]] const AsmNode& node(uint32_t n) const { return nodes_[n]; }
  [[nodiscard]] const std::string& name(uint32_t n) const { return *names_[nodes_[n].name]; }
  // Gives every node its value. Values that go around a loop are taken as equal until a round shows otherwise.
  [[nodiscard]] Status number();
  // Equal numbers, equal values. Only after number().
  [[nodiscard]] uint32_t value(uint32_t n) const { return values_[n]; }

 private:
  using Table=std::map<std::vector<uint32_t>,uint32_t>;
  uint32_t compute(uint32_t n, Table& table);
  uint32_t maximum(uint32_t n, Table& table);
  void gather(uint32_t element, uint32_t name, std::vector<uint32_t>& leaves) const;
  [[nodiscard]] uint32_t whole(uint32_t element) const;
  [[nodiscard]] bool magnitude(uint32_t element) const;

  std::vector<AsmNode> nodes_;
  std::map<std::string,uint32_t> numbers_;
  std::vector<const std::string*> names_;
  std::vector<uint32_t> values_;                        // the first node with the value
  std::map<uint32_t,std::vector<uint32_t>> leaves_;     // of each maximum's value
  std::set<uint32_t> magnitudes_;                       // the maxima's values that have no sign
};
}
