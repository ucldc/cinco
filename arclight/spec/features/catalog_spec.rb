require "rails_helper"

RSpec.describe "Catalog pages", type: :feature do
  def stub_solr_get_response(path, fixture)
    stub_request(:get, %r{127\.0\.0\.1:8983/solr/blacklight-core/#{path}}).to_return(
      status: 200,
      body: Rails.root.join("fixtures", fixture).read,
      headers: { "Content-Type" => "application/json" }
    )
  end

  it "renders search results returned by Solr" do
    stub_request(:get, %r{127\.0\.0\.1:8983/solr/blacklight-core/select}).to_return(
      status: 200,
      body: Rails.root.join("fixtures/solr_empty_search_response.json").read,
      headers: { "Content-Type" => "application/json" }
    )

    visit "/search"

    expect(page).to have_css("#documents")
    expect(page).to have_text("Adrien and Jean Bouché collection on Panama")
  end

  it "renders the single finding aid page returned by Solr" do
    stub_solr_get_response("get", "solr_response_ms_008_xml.json")

    visit "/findaid/ms008-xml"

    expect(page).to have_css("h1", text: "Bouché (Adrien and Jean) collection on Panama")
    expect(page).to have_css("nav[aria-label='breadcrumb']")
    expect(page).to have_link("Printable guide [HTML]")
    expect(page).to have_css("#summary")
    expect(page).to have_text("MS 008")
  end

  it "renders the Collection Content sidebar hierarchy at this level" do
     stub_request(:get, %r{127\.0\.0\.1:8983/solr/blacklight-core/select}).to_return(
      status: 200,
      body: Rails.root.join("fixtures/solr_response_ms_008_xml_hierarchy.json").read,
      headers: { "Content-Type" => "application/json" }
    )


    visit "/findaid/ms008-xml/hierarchy?hierarchy=true"

    expect(page).to have_link("Series 1. Isthmian Canal development and construction, 1826-1999, undated")
    expect(page).to have_link("Series 10. Photographs, 1851-1979, undated")
  end

  it "renders the child finding aid page returned by Solr" do
    stub_solr_get_response("get", "solr_response_ms_008_xml_aspace_ref306_39x.json")

    visit "/findaid/ms008-xml_aspace_ref306_39xl"

    expect(page).to have_css("h1", text: "Bouché (Adrien and Jean) collection on Panama, 1699-2009, undated, bulk 1900-1990")
    expect(page).to have_css("dd", text: "1826-1999, undated")
    expect(page).to have_link("Printable guide [HTML]")
    expect(page).to have_css("h2", text: "Contents")
    expect(page).to have_text("Series 1. Isthmian Canal development and construction, 1826-1999, undated")
  end
end
