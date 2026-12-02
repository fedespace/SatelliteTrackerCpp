#pragma once
#include "../../external/sgp4/SGP4.h"
#include "TimeUTC.h"
#include "Tle.h"
#include "TimeUtils.h"
#include "../frames/FrameTransforms.h"
#include "../../external/httpLib/json.hpp"

// ========================

// Defining the structure of each point on the groundtrack
struct GroundTrack {
    std::string line1;
    std::string line2;
    std::string name;
    std::string norad;
    TimeUTC time;
    double lat;
    double lon;
    double alt;
    std::string classification;
};

std::vector<GroundTrack> propagate (Tle tle, TimeUTC start, TimeUTC end, double step);

nlohmann::json serialize_gt(std::vector<GroundTrack> gt);