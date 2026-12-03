//
//  MainLayout.swift
//  Princeton2000
//
//  Migrated from MainTheme.swift to new Ignite Layout API
//

import Foundation
import Ignite

struct MainLayout: Layout {
    @Environment(\.articles) var articles
    @Environment(\.page) var page

    let reunion = Reunion.upcoming

    var body: some Document {
        Head {
            MetaLink(href: "/css/fonts.css", rel: .stylesheet)
            // tokens.css (generated from the Princeton 2000 theme) first, then site.css, which only consumes it
            MetaLink(href: "/css/tokens.css", rel: .stylesheet)
            MetaLink(href: "/css/site.css", rel: .stylesheet)

            // Structured data (JSON-LD)
            StructuredData("Organization", properties: [
                "name": "Princeton Class of 2000",
                "url": "https://reunions.princeton2000.org",
                "logo": "https://reunions.princeton2000.org/images/logos/P2000_25th_TigerHead_BECW.svg",
                "description": "Official website of the Princeton University Class of 2000, organizing reunions, class activities, and community engagement since 2000.",
                "foundingDate": "2000-06-06",
                "sameAs": socialLinkList.map(\.link),
                "knowsAbout": ["Princeton University", "Alumni Relations", "Class Reunions"],
                "contactPoint": [
                    "@type": "ContactPoint",
                    "contactType": "alumni relations",
                    "email": "social+web@princeton2000.org",
                    "url": "https://reunions.princeton2000.org/officers/"
                ] as [String: Any],
                "parentOrganization": [
                    "@type": "Organization",
                    "name": "Princeton University",
                    "url": "https://www.princeton.edu"
                ] as [String: Any]
            ] as [String: Any])

            StructuredData.webSite(
                name: "Princeton Class of 2000",
                url: "https://reunions.princeton2000.org",
                description: "Official site of the Princeton University Class of 2000 — reunions, class notes, and alumni engagement."
            )

            StructuredData.breadcrumbs()

            StructuredData.article(
                publisher: "Princeton Class of 2000",
                publisherURL: "https://reunions.princeton2000.org"
            )

            if page.url.path == "/" || page.url.path.isEmpty {
                StructuredData.event(
                    name: reunion.eventName,
                    startDate: reunion.startISO8601,
                    endDate: reunion.endISO8601,
                    locationName: "Princeton University",
                    locality: "Princeton",
                    region: "NJ",
                    postalCode: "08544",
                    organizer: (name: "Princeton Class of 2000", url: "https://reunions.princeton2000.org")
                )
            }

            // FAQPage schema — full set on /faq/, scoped subset on other pages
            if page.url.path.contains("faq") {
                faqPageSchema()
            } else {
                let pageFAQs = faqsForCurrentPage()
                if !pageFAQs.isEmpty {
                    faqPageSchema(from: pageFAQs)
                }
            }
        }

        Body {
            // Google Tag Manager (body snippet)
            Include("/analytics/gtmBody.html")

            // Navigation
            NavBar()

            // Reunion Alert: hidden until the announcement date, gone once reunions end.
            // Links only once registration is open; otherwise a plain announcement.
            if reunion.showsBanner {
                Alert {
                    if let url = reunion.registrationLink {
                        Text {
                            Link(reunion.callToAction, target: url)
                                .target(.newWindow)
                                .relationship(.noOpener, .noReferrer)
                        }
                        .font(.title4)
                        .fontWeight(.semibold)
                        .horizontalAlignment(.center)
                    } else {
                        Text(reunion.callToAction)
                            .font(.title4)
                            .fontWeight(.semibold)
                            .horizontalAlignment(.center)
                    }
                }
                .role(.secondary)
            }

            // Main page content
            content

            // Page-specific FAQ Accordion
            faqAccordion()

            Divider()

            // Social links
            Group {
                SocialLinks()
            }
            .padding(.horizontal)

            // Instagram embed
            Group {
                Include("instagramEmbed.html")
            }
            .padding(.horizontal)

            Spacer()

            // Footer
            Copyright()
        }
    }

    // FAQs matching the current page title by tag
    private func faqsForCurrentPage() -> [Article] {
        let pageTitleLower = page.title.lowercased()
        return articles.typed("faq").filter { article in
            article.tags?.map { $0.lowercased() }.contains(pageTitleLower) ?? false
        }.sorted { ($0.tags?.first ?? "") < ($1.tags?.first ?? "") }
    }

    // FAQPage JSON-LD schema — all FAQs (for /faq/) or a scoped subset
    private func faqPageSchema(from subset: [Article]? = nil) -> StructuredData {
        let faqArticles = subset ?? articles.typed("faq").filter { $0.metadata["question"] != nil }
        let qaEntries: [[String: Any]] = faqArticles.compactMap { faq in
            guard let question = faq.metadata["question"] as? String else { return nil }
            return [
                "@type": "Question",
                "name": question,
                "acceptedAnswer": [
                    "@type": "Answer",
                    "text": faq.text
                ] as [String: Any]
            ] as [String: Any]
        }
        return StructuredData("FAQPage", properties: [
            "mainEntity": qaEntries
        ] as [String: Any])
    }

    // Helper to generate FAQ accordion based on current page
    @HTMLBuilder
    private func faqAccordion() -> some HTML {
        let filteredFAQs = faqsForCurrentPage()

        if !filteredFAQs.isEmpty {
            Accordion {
                for faq in filteredFAQs {
                    Item(faq.metadata["question"] as? String ?? faq.title) {
                        Text(markdown: faq.text)
                    }
                }
            }
        }
    }
}
