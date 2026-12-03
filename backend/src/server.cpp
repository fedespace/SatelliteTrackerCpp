#include "../external/httpLib/httplib.h"
#include "../external/httpLib/json.hpp"
#include "domain/Tle.h"
#include "domain/sgp4Propagator.h"
#include "domain/PassPrediction.h"

// ========================

int main() {

    httplib::Server svr;

    svr.Post("/groundtrack/tle", [](const httplib::Request& req, httplib::Response& res) {

        auto body = nlohmann::json::parse(req.body);

        // Fetch from body
        Tle tle;
        tle.name = body["name"].get<std::string>();
        tle.line1 = body["line1"].get<std::string>();
        tle.line2 = body["line2"].get<std::string>();
        std::string startString = body["startTime"].get<std::string>();
        std::string endString = body["endTime"].get<std::string>();
        std::string stepString = body["stepInterval"].get<std::string>();
        double step;
        if (stepString != "") {
            step = std::stod(stepString);
        } else {
            step = 60.0 / 60.0; // default value: 1 min [min]
        }

        // Convert times in TimeUTC objects
        TimeUTC start = string2time(startString);
        TimeUTC end = string2time(endString);

        // Use function propagate() to get the grountrack object
        std::vector<GroundTrack> gt = propagate(tle, start, end, step);
        std::vector<double> lat_vec, lon_vec;
        for (int i = 0; i < gt.size(); i++) {
            lat_vec.push_back(gt[i].lat);
            lon_vec.push_back(gt[i].lon);
        }

        // Serialize the result to JSON
        nlohmann::json result = serialize_gt(gt);

        res.set_content(result.dump(), "application/json");
    });

    svr.Post("/groundtrack/name", [](const httplib::Request& req, httplib::Response& res) {
        auto body = nlohmann::json::parse(req.body);
        
        // Input type: Satellite Name (already parsed with spaces removed)
        std::string satName = body["name"].get<std::string>();
        Tle tle = fetchTLE("name", satName);

        // Get other inputs from frontend
        std::string startString = body["startTime"].get<std::string>();
        std::string endString = body["endTime"].get<std::string>();
        std::string stepString = body["stepInterval"].get<std::string>();
        double step;
        if (stepString != "") {
            step = std::stod(stepString);
        } else {
            step = 60.0 / 60.0; // default value: 1 min [min]
        }

        // Convert times in TimeUTC objects
        TimeUTC start = string2time(startString);
        TimeUTC end = string2time(endString);

        // Use function propagate() to get the grountrack object
        std::vector<GroundTrack> gt = propagate(tle, start, end, step);
        std::vector<double> lat_vec, lon_vec;
        for (int i = 0; i < gt.size(); i++) {
            lat_vec.push_back(gt[i].lat);
            lon_vec.push_back(gt[i].lon);
        }

        // Serialize the result to JSON
        nlohmann::json result = serialize_gt(gt);

        res.set_content(result.dump(), "application/json");
    });

    svr.Post("/groundtrack/norad", [](const httplib::Request& req, httplib::Response& res) {
        auto body = nlohmann::json::parse(req.body);
       
        std::string noradID = body["norad"].get<std::string>();
        Tle tle = fetchTLE("norad", noradID);

        // Get other inputs from frontend
        std::string startString = body["startTime"].get<std::string>();
        std::string endString = body["endTime"].get<std::string>();
        std::string stepString = body["stepInterval"].get<std::string>();
        double step;
        if (stepString != "") {
            step = std::stod(stepString);
        } else {
            step = 60.0 / 60.0; // default value: 1 min [min]
        }

        // Convert times in TimeUTC objects
        TimeUTC start = string2time(startString);
        TimeUTC end = string2time(endString);

        // Use function propagate() to get the grountrack object
        std::vector<GroundTrack> gt = propagate(tle, start, end, step);
        std::vector<double> lat_vec, lon_vec;
        for (int i = 0; i < gt.size(); i++) {
            lat_vec.push_back(gt[i].lat);
            lon_vec.push_back(gt[i].lon);
        }

        // Serialize the result to JSON
        nlohmann::json result = serialize_gt(gt);

        res.set_content(result.dump(), "application/json");
    });

    svr.Post("/gs/passes", [](const httplib::Request& req, httplib::Response& res) {
        auto body = nlohmann::json::parse(req.body);

        Tle tle;
        tle.name = body["name"].get<std::string>();
        tle.line1 = body["line1"].get<std::string>();
        tle.line2 = body["line2"].get<std::string>();
        std::string startString = body["startTime"].get<std::string>();
        std::string endString = body["endTime"].get<std::string>();
        double gsLat = std::stod(body["gsLat"].get<std::string>());
        double gsLon = std::stod(body["gsLon"].get<std::string>());
        double gsAlt = std::stod(body["gsAlt"].get<std::string>());
        double gsMask = std::stod(body["gsMask"].get<std::string>());

        TimeUTC start = string2time(startString); // [UTC]
        TimeUTC end = string2time(endString); // [UTC]

        std::vector<PassPrediction> passes = passTimes(tle, start, end, gsLat, gsLon, gsAlt, gsMask, 5.0);

        std::string aos;
        std::string los;
        nlohmann::json result;

        for (int i = 0; i < passes.size(); i++) {
            int id = passes[i].id; 
            result[id]["id"] = id;
            aos = time2string(passes[i].AOS);
            aos.substr(0, aos.length() - 7);
            result[id]["aos"] = aos;
            los = time2string(passes[i].LOS);
            los.substr(0, los.length() - 7);
            result[id]["los"] = time2string(passes[i].LOS);
            result[id]["maxEl"] = std::to_string(passes[i].max_el);
            result[id]["duration"] = std::to_string(passes[i].duration);
            result[id]["quality"] = passes[i].qos;
            result[id]["visible"] = std::to_string(passes[i].passIsVisible);
            }
        
        res.set_content(result.dump(), "application/json");
    
    });

    svr.Post("/alerts", [](const httplib::Request& req, httplib::Response& res) {

        auto body = nlohmann::json::parse(req.body);

        Tle tle;

        std::cout << "body" << std::endl;
        
        // Parsing the body into TLE variable
        std::string inputType = body.at("input");
        std::string searchItem = body.at("item");

        if (inputType == "NORAD") {
            tle = fetchTLE("norad", searchItem);
        } else {
            tle = fetchTLE("name", searchItem);
        }

        // Parsing time and location
        std::string startString = body.at("start");
        std::string endString = body.at("end");
        std::string gsLat = body.at("lat");
        std::string gsLon = body.at("lon");
        std::string gsAlt = body.at("alt");
        int gsMask = body.at("mask");
        bool isVisible = body["visible"].get<bool>();
        std::string thresholdQOS = body["expQuality"].get<std::string>();
        TimeUTC start = string2time(startString); // [UTC]
        TimeUTC end = string2time(endString); // [UTC]

        // Running the pass prediction algorithm considering albitrary step of 5.0s
        std::vector<PassPrediction> passes = passTimes(tle, start, end, std::stod(gsLat), std::stod(gsLon), std::stod(gsAlt), double(gsMask), 5.0);

        std::cout << gsAlt << std::endl;

        // Fetching AOS times out of it
        std::string aos;
        nlohmann::json result;

        int lowerLimit;
        if (thresholdQOS == "POOR") {lowerLimit = 0; } 
        else if (thresholdQOS == "FAIR") {lowerLimit = 25; } 
        else if (thresholdQOS == "GOOD") {lowerLimit = 50; } 
        else {lowerLimit = 75; } 

        int passID = 0;
        for (int i = 0; i < passes.size(); i++) {
            std::cout << "pass number: " << i << std::endl;

            PassPrediction singlePass = passes[i];
            // singlePass.qos: string
            // singlePass.passIsVisible: bool
            // singlePass.aos: timeUTC
            int QOS;
            if (singlePass.qos == "POOR") {QOS = 0; } 
            else if (singlePass.qos == "FAIR") {QOS = 25; } 
            else if (singlePass.qos == "GOOD") {QOS = 50; } 
            else {QOS = 75; } 

            // isVisible request is either 0 or 1 (non-visible acceptable, visible required)
            std::cout << "isVisible request: " << isVisible << ", pass is visible? " << singlePass.passIsVisible << "\n";
            std::cout << "minQOS request: " << thresholdQOS << ", QOS of the pass? " << singlePass.qos << "\n";
            if (isVisible == 0) {
                if (QOS >= lowerLimit) {
                    result[passID]["id"] = passID;
                    aos = time2string(singlePass.AOS); // string
                    aos.substr(0, aos.length() - 7);
                    std::cout << aos << "\n";
                    result[passID]["aos"] = aos; // string
                    result[passID]["quality"] = singlePass.qos; // string
                    result[passID]["visible"] = singlePass.passIsVisible; // bool
                    passID++;
                    std::cout << "Pass registered.\n"; 
                } else {
                    std::cout << "Pass NOT registered.\n";
                }
            } else {
                if (singlePass.passIsVisible == 1 && QOS >= lowerLimit) {
                    if (QOS >= lowerLimit) {
                    result[passID]["id"] = passID;
                    aos = time2string(singlePass.AOS); // string
                    aos.substr(0, aos.length() - 7);
                    std::cout << aos << "\n";
                    result[passID]["aos"] = aos; // string
                    result[passID]["quality"] = singlePass.qos; // string
                    result[passID]["visible"] = singlePass.passIsVisible; // bool
                    std::cout << "Pass registered.\n"; 
                    passID++;
                    } else {
                        std::cout << "Pass NOT registered.\n";
                    } 
                }
            }
        }
        

        res.set_content(result.dump(), "application/json");
    
    });

    std::cout << "Server listening on port 8080" << std::endl;
    svr.listen("127.0.0.1", 8080);
}