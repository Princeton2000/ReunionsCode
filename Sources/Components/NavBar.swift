//
//  NavBar.swift
//  Princeton2000
//
//  Navigation bar component migrated to new Ignite API
//

import Foundation
import Ignite

struct NavBar: HTML {
    func logo(
        _ image: String = "/images/Logo_2000Reunion_TIGER_Color_60px.png",
        altText: String = "Princeton 2000 Tiger Logo",
        _ width: Int = 72,
        _ height: Int = 72
    ) -> String {
        return "<img src=\"\(image)\" alt=\"\(altText)\" aria-label=\"\(altText)\" class=\"img-fluid mx-auto\" style=\"width: \(width)px; height: \(height)px\">"
    }

    /// The site name, set in the display face. Its look is the `.site-title` rule in site.css.
    func header(_ message: String = "PRINCETON 2000") -> String {
        "<div class=\"site-title tayLennon\">\(message)</div>"
    }

    /// The motto under it. Its look is the `.site-kicker` rule in site.css.
    func kicker(_ message: String = "BID EVERY CARE WITHDRAW") -> String {
        "<div class=\"site-kicker tayLennon\">\(message)</div>"
    }

    func navBarString(logo: String, _ header: String, _ kicker: String) -> String {
        return """
   \(logo)
   <div style="text-align: center;">\(header)\(kicker)</div>
"""
    }

    var body: some HTML {
        NavigationBar(
            logo: navBarString(
                logo: logo("/images/logos/P2000_25th_TigerHead_BECW.svg", altText: "Princeton 2000 Tiger Logo", 100, 100),
                header("Princeton 2000"),
                kicker("Bid Every Care Withdraw")
            )
        ) {
//            Link("Jacket", target: "https://tinyurl.com/2000jacket")
            Link("Store", target: "https://tinyurl.com/2000store")
            Link("Notes", target: Notes())
            Link("Library", target: Library())
            Link("Dues", target: Dues())
            Link("Leadership", target: Leadership())
            Link("Constitution", target: Constitution())
            Link("AG", target: CommitteeAG())
            Link("Honoraries", target: HonoraryClassmates())
            // Labelled for the reunion this menu's pages actually describe (2025),
            // not the upcoming one — these are the 25th Reunion's registration,
            // housing, schedule, and jacket pages until that content is refreshed.
            Dropdown("Reunions 2025") {
                Link("Registration", target: Registration())
                Link("Housing", target: Housing())
                Link("Schedule", target: Schedule())
                Link("Kids", target: Kids())
                Link("Theme", target: BidEveryCareWithdraw())
                Link("Jacket", target: Jacket())
                Link("Service", target: "https://www.letherplay.org/princeton-reunions-2025")
                Link("Reunions Committee", target: CommitteeReunions())
                Link("Crew", target: Crew())
            }
            .role(.secondary)
            .dropdownSize(.large)
        }
        .navigationItemAlignment(.trailing)
    }
}
