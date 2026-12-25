#pragma once
#include "core/status.hpp"
#include "serve/image_api.hpp"
#include <span>
#include <string>

namespace zero { class ZeContext; }

namespace zero::serve {
// The files of Qwen-Image and what draws with them.
struct ImageFiles {
  std::vector<std::string> diffusion;
  std::string llm, vae, mmproj;
  // Takes the flag if it is one of --diffusion-model, --llm, --vae and --image-mmproj.
  [[nodiscard]] bool set(std::string_view flag, std::string_view value);
  // Leaves out diffusion models that are not there; fails without one, or without the other files.
  [[nodiscard]] Status check();
};
// Runs one image; `need` is the memory it takes. The default just runs it.
using ImageTurn=std::function<Status(uint64_t need, const ImageApi::Progress&, const std::function<Status()>& work)>;
class ImageService {
 public:
  explicit ImageService(ImageFiles files, ImageTurn turn={});
  ~ImageService();
  ImageService(const ImageService&)=delete;
  ImageService& operator=(const ImageService&)=delete;
  ImageApi& api() { return api_; }
 private:
  [[nodiscard]] Result<std::vector<uint8_t>> draw(const ImageRequest&, const ImageApi::Progress&);
  ImageFiles files_;
  ImageTurn turn_;
  std::vector<ImageModel> models_;
  std::unique_ptr<ZeContext> context_;  // made for the first image
  ImageApi api_;
};
// `zero serve --diffusion-model FILE --llm FILE --vae FILE [--mmproj FILE] [--port N]`: Qwen-Image alone, on 127.0.0.1.
[[nodiscard]] Result<int> run_image_server(int argc, const char* const* argv);
}
