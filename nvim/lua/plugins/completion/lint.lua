return {
  "mfussenegger/nvim-lint",
  ft = "fortran",
  config = function()
    local lint = require("lint")

    local gfortran_diagnostic_args = {
      "-fsyntax-only",
      "-Wall",
      "-Wextra",
      "-Wimplicit-interface",
      "-fimplicit-none",
      "-fmax-errors=0"
    }

    lint.linters_by_ft = {
      fortran = {
        "gfortran",
      },
    }

    -- gfortran reads the buffer from stdin, so it reports "<stdin>" as file name: skip that field
    local pattern = "^[^:]+:(%d+):(%d+):%s+([^:]+):%s+(.*)$"
    local groups = { "lnum", "col", "severity", "message" }
    local severity_map = {
      ["Error"] = vim.diagnostic.severity.ERROR,
      ["Warning"] = vim.diagnostic.severity.WARN,
    }
    local defaults = { ["source"] = "gfortran" }

    local required_args = {
      "-fdiagnostics-plain-output",
      "-x", "f95",
      -- .f90/.f95/.f03/.f08 are free form, .f/.for are fixed form
      function()
        return vim.fn.expand("%:e"):lower():match("^f%d%d$") and "-ffree-form" or "-ffixed-form"
      end,
      -- find modules and includes next to the file
      function()
        return "-I" .. vim.fn.expand("%:p:h")
      end,
    }
    local args = vim.list_extend(required_args, gfortran_diagnostic_args)
    table.insert(args, "-") -- read source from stdin

    lint.linters.gfortran = {
      cmd = "gfortran",
      stdin = true,
      append_fname = false,
      stream = "stderr",
      env = nil,
      args = args,
      ignore_exitcode = true,
      parser = require("lint.parser").from_pattern(pattern, groups, severity_map, defaults),
    }

    -- Lint the buffer as you edit, no need to save it
    vim.api.nvim_create_autocmd({ "BufEnter", "InsertLeave", "BufWritePost", "TextChanged" }, {
      group = vim.api.nvim_create_augroup("FortranLint", { clear = true }),
      callback = function(ev)
        if vim.bo[ev.buf].filetype == "fortran" then
          lint.try_lint()
        end
      end,
    })

    lint.try_lint()
  end
}
