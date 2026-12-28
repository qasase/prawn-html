# frozen_string_literal: true

RSpec.describe 'Lists' do
  let(:pdf) { Prawn::Document.new(page_size: 'A4', page_layout: :portrait) }

  before do
    PrawnHtml.append_html(pdf, html)
  end

  context 'with a nested ordered list' do
    let(:html) do
      <<~HTML
        <ol>
          <li>First</li>
          <li>Second<ol><li>Child</li><li>Sibling</li></ol></li>
          <li>Third</li>
        </ol>
      HTML
    end

    it 'prefixes nested numbers with the parent number and resumes the outer list' do
      expect(PDF::Inspector::Text.analyze(pdf.render).strings).to eq(
        ['1. First', '2. Second', '2.1 Child', '2.2 Sibling', '3. Third']
      )
    end
  end

  context 'with an empty ul list' do
    let(:html) do
      <<~HTML
        <ul>
        </ul>
      HTML
    end

    it 'renders no strings', :aggregate_failures do
      text_analysis = PDF::Inspector::Text.analyze(pdf.render)

      expect(text_analysis.strings).to be_empty
      expect(text_analysis.font_settings).to be_empty
      expect(text_analysis.positions).to be_empty
    end
  end

  context 'with an ul list' do
    let(:html) do
      <<~HTML
        <ul>
          <li>First item</li>
          <li>Second item</li>
          <li>Third item</li>
        </ul>
      HTML
    end

    it 'renders the list of elements', :aggregate_failures do
      text_analysis = PDF::Inspector::Text.analyze(pdf.render)

      expected_array = [{ name: TestUtils.default_font_family, size: TestUtils.default_font_size }] * 3

      expect(text_analysis.strings).to match_array(['• First item', '• Second item', '• Third item'])
      expect(text_analysis.font_settings).to match_array(expected_array)

      font = TestUtils.default_font
      margin_left = PrawnHtml::Utils.convert_size(PrawnHtml::Tags::Ul::MARGIN_LEFT.to_s)
      x = pdf.page.margins[:left] + margin_left
      y = pdf.y - font.ascender - PrawnHtml::Utils.convert_size(PrawnHtml::Tags::Ul::MARGIN_TOP.to_s)

      expected_array = [
        [x, y.round(5)],
        [x, (y - font.height - TestUtils.adjust_leading).round(5)],
        [x, (y - (font.height * 2) - (TestUtils.adjust_leading * 2)).round(5)]
      ]

      expect(text_analysis.positions).to match_array(expected_array)
    end
  end
end
