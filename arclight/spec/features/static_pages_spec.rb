require "rails_helper"

RSpec.describe "Static pages", type: :feature do
  describe "home page" do
    it "renders the main page structure" do
      visit "/"

      expect(page).to have_css(".home")
      expect(page).to have_css("#home-map")
      expect(page).to have_css("#calisphere-banner")
    end
  end
end
