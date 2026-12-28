# Test on local installation

**This folder is `.Rbuildignored`**.

Run the snapshot tests locally with the following commands:

``` r

# Load package
devtools::load_all()

testthat::local_on_cran(FALSE)

testthat::test_dir("tests/testthat/test_local", 
                   package = "mapSpain", 
                   load_package = "source"
                   )

withr::deferred_clear()
```
