register_report <- function(sitemap, url) {
  xml <- xml2::read_xml(sitemap)
  locate <- function(x) xml2::xml_text(xml2::xml_find_all(x, "//*[local-name()='loc']"))
  before <- locate(xml)
  if (!url %in% before) {
    node <- xml2::xml_add_child(xml2::xml_root(xml), "url")
    xml2::xml_add_child(node, "loc", url)
    xml2::write_xml(xml, sitemap)
  }
  after <- locate(xml2::read_xml(sitemap))
  stopifnot(identical(after[after != url], before[before != url]), sum(after == url) == 1L)
}
