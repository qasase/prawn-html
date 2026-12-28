# frozen_string_literal: true

RSpec.describe 'Instance' do
  it 'preserves the styles in the instance' do
    pdf = Prawn::Document.new(page_size: 'A4')
    phtml = PrawnHtml::Instance.new(pdf)
    css = <<~CSS
      h1 { color: green }
      i { color: red }
    CSS
    phtml.append(css: css)
    phtml.append(html: '<h1>Some <i>HTML</i> before</h1>')
    pdf.text 'Some Prawn text'
    phtml.append(html: '<h1>Some <i>HTML</i> after</h1>')

    expected_file = File.expand_path('../../examples/instance.pdf', __dir__)
    expect(TestUtils.pdf_contents(StringIO.new(pdf.render))).to eq(TestUtils.pdf_contents(expected_file))
  end
end
