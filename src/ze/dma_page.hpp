#pragma once
#include "ze/context.hpp"

namespace zero {
class ZeDmaPage {
 public:
  [[nodiscard]] static Result<std::shared_ptr<ZeDmaPage>> create(ZeContext&,ze_physical_mem_handle_t,size_t);
  ~ZeDmaPage();
  ZeDmaPage(const ZeDmaPage&)=delete;
  ZeDmaPage& operator=(const ZeDmaPage&)=delete;
 private:
  friend class ZeDmaWrites;
  ZeDmaPage()=default;
  [[nodiscard]] Status sync(bool begin);
  int fd_=-1;
  size_t size_=0;
  uint8_t* cpu_=nullptr;
  bool writing_=false;
};
}
