# frozen_string_literal: true

RSpec.describe 'Samples' do
  Dir[File.expand_path('../../examples/*.html', __dir__)].sort.each do |file|
    it "renders the expected output for #{File.basename(file)}", :aggregate_failures do
      html = File.read(file)
      pdf = Prawn::Document.new(page_size: 'A4', page_layout: :portrait)
      PrawnHtml.append_html(pdf, html)
      expected_file = file.sub(/\.html\Z/, '.pdf')
      expect(TestUtils.pdf_contents(StringIO.new(pdf.render))).to eq(TestUtils.pdf_contents(expected_file))
    end
  end
end
