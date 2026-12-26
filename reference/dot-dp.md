# Get dpolars function translation without loading their original package

Use `.dp$function_name()` to get access to the functions that are
translated by `dpolars` without loading the package these functions
originally come from.

This may be useful in cases where you want to benefit from the interface
of these functions but don't want to add some `tidyverse` dependencies
to your project (e.g. `stringr` because it might be slow to build the
package in some cases).

Note that the name of the package that originally provided the function
must be appended to the function name. For instance, if you want to use
[`stringr::str_extract()`](https://stringr.tidyverse.org/reference/str_extract.html)
without loading `stringr`, you can do so with
`.dp$str_extract_stringr()`. This is because multiple packages may have
a function named `str_extract()`, so we need to inform `dpolars` of
which translation we want exactly.

**Note:** using `.dp` will make it harder to convert `dpolars` code to
run with other `tidyverse`-based backends because `.dp` will be unknown
to those backends. If you expect to switch between `dpolars`, the
original `tidyverse`, and `tidyverse`-based backends, you should avoid
using `.dp`and load the original packages in the session instead.

This is similar to the `dd` object in `duckplyr` and to the `.sql`
object in `dbplyr`.

## Usage

``` r
.dp
```

## Examples

``` r
# List of all functions stored in this object
sort(names(.dp))
#> character(0)

dat <- polars::pl$DataFrame(x = 1:5) |> as_dpolars_df()
dat |>
  mutate(y = .dp$between_dplyr(x, 2, 4))
#> shape: (5, 2)
#> ┌─────┬───────┐
#> │ x   ┆ y     │
#> │ --- ┆ ---   │
#> │ i32 ┆ bool  │
#> ╞═════╪═══════╡
#> │ 1   ┆ false │
#> │ 2   ┆ true  │
#> │ 3   ┆ true  │
#> │ 4   ┆ true  │
#> │ 5   ┆ false │
#> └─────┴───────┘
```
