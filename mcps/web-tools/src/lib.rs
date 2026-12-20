mod citations;
// Reuse the production transport in the local-only end-to-end fixture.
#[cfg(test)]
extern crate self as zero_web_tools;
pub mod config;
pub mod coordination;
pub mod coordination_config;
pub mod decoding;
pub mod destination;
pub mod extraction;
pub mod fetch;
mod help;
#[cfg(all(test, feature = "http"))]
mod http;
#[cfg(all(test, feature = "http"))]
mod http_calls;
pub mod jobs;
mod lists;
mod markdown;
mod markdown_convert;
pub mod metrics;
mod model;
mod model_json;
mod page_budget;
mod passages;
pub mod progress;
pub mod research;
pub mod search;
mod search_format;
pub mod search_options;
pub mod search_tools;
pub mod selection;
pub mod service;
mod service_http;
mod service_research;
#[cfg(test)]
mod stdio;
#[cfg(test)]
mod stdio_admission;
#[cfg(test)]
mod stdio_invalid;
mod style;
mod tables;
pub mod tools;
pub mod validation;
