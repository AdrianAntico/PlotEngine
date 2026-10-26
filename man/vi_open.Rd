\name{vi_open}
\alias{vi_open}
\title{Reopen an editable authored visualization}
\usage{vi_open(file)}
\arguments{\item{file}{An editable RDS file created by vi_save().}}
\value{The retained chart, player or display.}
\description{Reopens an authored R visualization for the ordinary customization, composition and export APIs. It preserves supplied data and callbacks; it does not capture a live browser or application session.}
