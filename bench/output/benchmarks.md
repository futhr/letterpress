Benchmark

Stable local run of Letterpress rendering, artifact, and compiler boundaries.

## System

Benchmark suite executing on the following system:

<table style="width: 1%">
  <tr>
    <th style="width: 1%; white-space: nowrap">Operating System</th>
    <td>macOS</td>
  </tr><tr>
    <th style="white-space: nowrap">CPU Information</th>
    <td style="white-space: nowrap">Apple M5 Pro</td>
  </tr><tr>
    <th style="white-space: nowrap">Number of Available Cores</th>
    <td style="white-space: nowrap">4</td>
  </tr><tr>
    <th style="white-space: nowrap">Available Memory</th>
    <td style="white-space: nowrap">48 GB</td>
  </tr><tr>
    <th style="white-space: nowrap">Elixir Version</th>
    <td style="white-space: nowrap">1.20.4</td>
  </tr><tr>
    <th style="white-space: nowrap">Erlang Version</th>
    <td style="white-space: nowrap">29.0.4</td>
  </tr>
</table>

## Configuration

Benchmark suite executing with the following configuration:

<table style="width: 1%">
  <tr>
    <th style="width: 1%">:time</th>
    <td style="white-space: nowrap">5 s</td>
  </tr><tr>
    <th>:parallel</th>
    <td style="white-space: nowrap">1</td>
  </tr><tr>
    <th>:warmup</th>
    <td style="white-space: nowrap">2 s</td>
  </tr>
</table>

## Statistics



Run Time

<table style="width: 1%">
  <tr>
    <th>Name</th>
    <th style="text-align: right">IPS</th>
    <th style="text-align: right">Average</th>
    <th style="text-align: right">Deviation</th>
    <th style="text-align: right">Median</th>
    <th style="text-align: right">99th&nbsp;%</th>
  </tr>

  <tr>
    <td style="white-space: nowrap">escape HTML attribute, plain</td>
    <td style="white-space: nowrap; text-align: right">158.94 K</td>
    <td style="white-space: nowrap; text-align: right">6.29 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;165.57%</td>
    <td style="white-space: nowrap; text-align: right">5.50 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">23.92 &micro;s</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">escape HTML attribute, trailing ampersand</td>
    <td style="white-space: nowrap; text-align: right">54.44 K</td>
    <td style="white-space: nowrap; text-align: right">18.37 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;1160.10%</td>
    <td style="white-space: nowrap; text-align: right">15.46 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">30.67 &micro;s</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">decode artifact</td>
    <td style="white-space: nowrap; text-align: right">22.96 K</td>
    <td style="white-space: nowrap; text-align: right">43.56 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;264.32%</td>
    <td style="white-space: nowrap; text-align: right">40.96 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">92.10 &micro;s</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">encode artifact</td>
    <td style="white-space: nowrap; text-align: right">17.15 K</td>
    <td style="white-space: nowrap; text-align: right">58.32 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;541.13%</td>
    <td style="white-space: nowrap; text-align: right">48.96 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">127.00 &micro;s</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">render text scalar</td>
    <td style="white-space: nowrap; text-align: right">11.95 K</td>
    <td style="white-space: nowrap; text-align: right">83.67 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;81.93%</td>
    <td style="white-space: nowrap; text-align: right">74 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">238.75 &micro;s</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">render email channels</td>
    <td style="white-space: nowrap; text-align: right">4.96 K</td>
    <td style="white-space: nowrap; text-align: right">201.65 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;29.90%</td>
    <td style="white-space: nowrap; text-align: right">188.21 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">371.89 &micro;s</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">render text 100-item loop</td>
    <td style="white-space: nowrap; text-align: right">3.29 K</td>
    <td style="white-space: nowrap; text-align: right">304.30 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;315.93%</td>
    <td style="white-space: nowrap; text-align: right">213 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">1689.38 &micro;s</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">escape HTML attribute, quoted</td>
    <td style="white-space: nowrap; text-align: right">2.75 K</td>
    <td style="white-space: nowrap; text-align: right">363.18 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;190.00%</td>
    <td style="white-space: nowrap; text-align: right">327.29 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">515.40 &micro;s</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">compile text</td>
    <td style="white-space: nowrap; text-align: right">0.0760 K</td>
    <td style="white-space: nowrap; text-align: right">13165.65 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;63.77%</td>
    <td style="white-space: nowrap; text-align: right">9820.33 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">59166.71 &micro;s</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">compile MJML email</td>
    <td style="white-space: nowrap; text-align: right">0.0622 K</td>
    <td style="white-space: nowrap; text-align: right">16066.53 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">&plusmn;57.26%</td>
    <td style="white-space: nowrap; text-align: right">14491.02 &micro;s</td>
    <td style="white-space: nowrap; text-align: right">58697.82 &micro;s</td>
  </tr>

</table>


Run Time Comparison

<table style="width: 1%">
  <tr>
    <th>Name</th>
    <th style="text-align: right">IPS</th>
    <th style="text-align: right">Slower</th>
  <tr>
    <td style="white-space: nowrap">escape HTML attribute, plain</td>
    <td style="white-space: nowrap;text-align: right">158.94 K</td>
    <td>&nbsp;</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">escape HTML attribute, trailing ampersand</td>
    <td style="white-space: nowrap; text-align: right">54.44 K</td>
    <td style="white-space: nowrap; text-align: right">2.92x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">decode artifact</td>
    <td style="white-space: nowrap; text-align: right">22.96 K</td>
    <td style="white-space: nowrap; text-align: right">6.92x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">encode artifact</td>
    <td style="white-space: nowrap; text-align: right">17.15 K</td>
    <td style="white-space: nowrap; text-align: right">9.27x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">render text scalar</td>
    <td style="white-space: nowrap; text-align: right">11.95 K</td>
    <td style="white-space: nowrap; text-align: right">13.3x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">render email channels</td>
    <td style="white-space: nowrap; text-align: right">4.96 K</td>
    <td style="white-space: nowrap; text-align: right">32.05x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">render text 100-item loop</td>
    <td style="white-space: nowrap; text-align: right">3.29 K</td>
    <td style="white-space: nowrap; text-align: right">48.36x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">escape HTML attribute, quoted</td>
    <td style="white-space: nowrap; text-align: right">2.75 K</td>
    <td style="white-space: nowrap; text-align: right">57.72x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">compile text</td>
    <td style="white-space: nowrap; text-align: right">0.0760 K</td>
    <td style="white-space: nowrap; text-align: right">2092.5x</td>
  </tr>

  <tr>
    <td style="white-space: nowrap">compile MJML email</td>
    <td style="white-space: nowrap; text-align: right">0.0622 K</td>
    <td style="white-space: nowrap; text-align: right">2553.55x</td>
  </tr>

</table>



Memory Usage

<table style="width: 1%">
  <tr>
    <th>Name</th>
    <th style="text-align: right">Average</th>
    <th style="text-align: right">Factor</th>
  </tr>
  <tr>
    <td style="white-space: nowrap">escape HTML attribute, plain</td>
    <td style="white-space: nowrap">0.0859 KB</td>
    <td>&nbsp;</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">escape HTML attribute, trailing ampersand</td>
    <td style="white-space: nowrap">4.84 KB</td>
    <td>56.36x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">decode artifact</td>
    <td style="white-space: nowrap">70.40 KB</td>
    <td>819.18x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">encode artifact</td>
    <td style="white-space: nowrap">85.03 KB</td>
    <td>989.45x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">render text scalar</td>
    <td style="white-space: nowrap">13.16 KB</td>
    <td>153.09x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">render email channels</td>
    <td style="white-space: nowrap">13.31 KB</td>
    <td>154.91x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">render text 100-item loop</td>
    <td style="white-space: nowrap">13.19 KB</td>
    <td>153.45x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">escape HTML attribute, quoted</td>
    <td style="white-space: nowrap">1.75 KB</td>
    <td>20.36x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">compile text</td>
    <td style="white-space: nowrap">192.11 KB</td>
    <td>2235.45x</td>
  </tr>
    <tr>
    <td style="white-space: nowrap">compile MJML email</td>
    <td style="white-space: nowrap">388.90 KB</td>
    <td>4525.36x</td>
  </tr>
</table>