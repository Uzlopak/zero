#pragma once
#include "dispatch_analytics.hpp"
#include <sstream>

namespace zero {
std::string mermaid_escape(std::string_view);
std::string timing_label(const TimingRow&);
std::string geometry_label(const RecordedDispatch&, const DispatchAnalytics*, const AnalyticsOptions&);
std::string gap_label(const GraphAnalytics*, uint32_t command);
void analytics_header(std::ostream&, const GraphAnalytics&);
void analytics_extras(std::ostream&, const DispatchGraph&, const GraphAnalytics&);
void timing_color(std::ostream&, std::string_view id, const TimingRow&, const HeatThresholds&);
std::string cache_counter_label(const DispatchAnalytics&);
void cache_counter_header(std::ostream&, const GraphAnalytics&);
}
